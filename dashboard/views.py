# views for dashboard
from django.shortcuts import render
from django.contrib.auth.decorators import login_required,permission_required
from core.decorators import manager_or_admin_required
from django.db.models import Count, Q, Sum, Avg
from django.utils import timezone
from datetime import datetime, timedelta
from django.contrib.auth.models import User

# Import models from all apps
from hr.models import Department, Position, Employee, ProbationPeriod, IDCard
from user_management.models import UserRoleAssignment
from zone.models import Building, Floor, Zone, Worker, WorkerProbationPeriod
from cards.models import WorkerIDCard, CardPrintingHistory
from billing.models import Invoice, Service, InvoiceLineItem
from payments.models import Payment
from document_tracking.models import DocumentSubmission, DocumentType
from core.models import Notification
from audit_management.models import AuditSession, AuditTrail

def safe_count(queryset):
    """Safely get count from queryset, return 0 if table doesn't exist."""
    try:
        return queryset.count()
    except Exception:
        return 0

def safe_aggregate(queryset, aggregation):
    """Safely perform aggregation, return 0 if fails."""
    try:
        result = queryset.aggregate(aggregation)
        return result[list(result.keys())[0]] or 0
    except Exception:
        return 0

@login_required
def dashboard_home(request):
    """Comprehensive dashboard view with global system statistics and insights."""
    
    # Date calculations for recent data
    today = timezone.now().date()
    this_week = today - timedelta(days=7)
    this_month = today - timedelta(days=30)
    
    # ============ CORE STATISTICS ============
    # People Management Statistics
    total_employees = safe_count(Employee.objects.all())
    active_employees = safe_count(Employee.objects.filter(employment_status='active'))
    total_workers = safe_count(Worker.objects.all())
    active_workers = safe_count(Worker.objects.filter(status='active'))
    total_vips = safe_count(Worker.objects.filter(is_vip=True))
    active_vips = safe_count(Worker.objects.filter(is_vip=True, status='active'))
    
    # Infrastructure Statistics
    total_buildings = safe_count(Building.objects.all())
    total_floors = safe_count(Floor.objects.all())
    total_zones = safe_count(Zone.objects.all())
    active_zones = safe_count(Zone.objects.filter(is_active=True))
    
    # Documents & Cards Statistics
    total_documents = safe_count(DocumentSubmission.objects.all())
    pending_documents = safe_count(DocumentSubmission.objects.filter(status='pending'))
    processed_documents = safe_count(DocumentSubmission.objects.filter(status='processed'))
    
    total_cards_printed = safe_count(CardPrintingHistory.objects.all())
    recent_cards = safe_count(CardPrintingHistory.objects.filter(created_at__gte=this_week))
    
    # Financial Statistics
    total_invoices = safe_count(Invoice.objects.all())
    total_revenue = safe_aggregate(Invoice.objects.filter(status='paid'), Sum('total_amount'))
    pending_invoices = safe_count(Invoice.objects.filter(status='pending'))
    pending_amount = safe_aggregate(Invoice.objects.filter(status='pending'), Sum('total_amount'))
    
    total_payments = safe_count(Payment.objects.all())
    total_payments_amount = safe_aggregate(Payment.objects.all(), Sum('amount'))
    
    # ============ RECENT ACTIVITY ============
    # Recent employees (last 7 days)
    recent_employees = Employee.objects.filter(
        created_at__gte=this_week
    ).order_by('-created_at')[:5]
    
    # Recent workers (last 7 days)
    recent_workers = Worker.objects.select_related('zone__created_by', 'building').filter(
        created_at__gte=this_week
    ).order_by('-created_at')[:5]
    
    # Recent VIPs (last 7 days)
    recent_vips = Worker.objects.filter(
        is_vip=True,
        created_at__gte=this_week
    ).select_related('zone', 'building').order_by('-created_at')[:5]
    
    # Recent document submissions
    recent_documents = DocumentSubmission.objects.filter(
        created_at__gte=this_week
    ).order_by('-created_at')[:5]
    
    # Recent invoices
    recent_invoices = Invoice.objects.filter(
        created_at__gte=this_week
    ).order_by('-created_at')[:5]
    
    # ============ ANALYTICAL DATA ============
    # Department distribution
    department_stats = []
    for dept in Department.objects.all()[:6]:
        employee_count = 0  # No longer have department relationship
        dept.employee_count = employee_count
        department_stats.append(dept)
    department_stats = sorted(department_stats, key=lambda x: x.employee_count, reverse=True)[:6]
    
    # Building occupancy
    building_stats = []
    for building in Building.objects.all()[:6]:
        worker_count = safe_count(Worker.objects.filter(building=building))
        # Building now belongs to one zone, not multiple zones
        zone_count = 1 if building.zone else 0
        building.worker_count = worker_count
        building.zone_count = zone_count
        building.total_occupancy = worker_count + zone_count
        building_stats.append(building)
    building_stats = sorted(building_stats, key=lambda x: x.total_occupancy, reverse=True)[:6]
    
    # Document types statistics - using choice field values
    document_type_stats = []
    if DocumentSubmission.objects.exists():
        document_type_counts = DocumentSubmission.objects.values('document_type').annotate(
            count=Count('id')
        ).order_by('-count')[:5]
        
        # Convert to objects with submission_count attribute for template compatibility
        for item in document_type_counts:
            doc_type_obj = type('DocumentTypeStat', (), {
                'name': dict(DocumentSubmission.DOCUMENT_TYPE_CHOICES).get(item['document_type'], item['document_type']),
                'submission_count': item['count'],
                'document_type': item['document_type']
            })()
            document_type_stats.append(doc_type_obj)
    
    # ============ STATUS DISTRIBUTIONS ============
    # Worker status distribution
    worker_status_stats = Worker.objects.values('status').annotate(
        count=Count('id')
    ).order_by('-count') if Worker.objects.exists() else []
    
    # VIP status distribution
    vip_type_stats = Worker.objects.filter(is_vip=True).values('status').annotate(
        count=Count('id')
    ).order_by('-count') if Worker.objects.filter(is_vip=True).exists() else []
    
    # Invoice status distribution
    invoice_status_stats = Invoice.objects.values('status').annotate(
        count=Count('id')
    ).order_by('-count') if Invoice.objects.exists() else []
    
    # ============ PROBATION TRACKING ============
    # Active probation periods (status is now tracked on Worker model)
    active_probations = safe_count(Worker.objects.filter(status__in=['probation', 'extended']))
    probations_ending_soon = safe_count(
        WorkerProbationPeriod.objects.filter(
            worker__status__in=['probation', 'extended'],
            original_end_date__lte=today + timedelta(days=7)
        )
    )
    
    # ============ NOTIFICATIONS & ALERTS ============
    unread_notifications = safe_count(Notification.objects.filter(is_read=False))
    recent_notifications = Notification.objects.filter(
        created_at__gte=this_week
    ).order_by('-created_at')[:5]
    
    # ============ SYSTEM HEALTH INDICATORS ============
    # Calculate system health metrics
    total_people = total_employees + total_workers + total_vips
    active_people = active_employees + active_workers + active_vips
    people_activity_rate = (active_people / total_people * 100) if total_people > 0 else 0
    
    document_processing_rate = (processed_documents / total_documents * 100) if total_documents > 0 else 0
    
    invoice_collection_rate = (safe_count(Invoice.objects.filter(status='paid')) / total_invoices * 100) if total_invoices > 0 else 0
    
    # ============ QUICK ACTIONS DATA ============
    quick_actions = [
        {
            'title': 'New Employee',
            'url': 'hr:employee_create',
            'icon': 'bi-person-plus',
            'color': 'primary',
            'description': 'Add new employee'
        },
        {
            'title': 'New Entry',
            'url': 'zone:worker_create',
            'icon': 'bi-people',
            'color': 'success',
            'description': 'Register new worker'
        },
        {
            'title': 'Process Documents',
            'url': 'document_tracking:submission_list',
            'icon': 'bi-file-earmark',
            'color': 'info',
            'description': 'Review submissions'
        },
        {
            'title': 'Create Invoice',
            'url': 'billing:invoice_create',
            'icon': 'bi-receipt',
            'color': 'dark',
            'description': 'Generate invoice'
        },
        {
            'title': 'ID Cards',
            'url': 'cards:id_cards_dashboard',
            'icon': 'bi-card-text',
            'color': 'secondary',
            'description': 'Manage ID cards'
        },
        {
            'title': 'User Control',
            'url': 'user_management:user_list',
            'icon': 'bi-person-gear',
            'color': 'primary',
            'description': 'Manage users & roles'
        }
    ]
    
    context = {
        # Core Statistics
        'total_employees': total_employees,
        'active_employees': active_employees,
        'total_workers': total_workers,
        'active_workers': active_workers,
        'total_vips': total_vips,
        'active_vips': active_vips,
        'total_buildings': total_buildings,
        'total_floors': total_floors,
        'total_zones': total_zones,
        'active_zones': active_zones,
        'total_documents': total_documents,
        'pending_documents': pending_documents,
        'processed_documents': processed_documents,
        'total_cards_printed': total_cards_printed,
        'recent_cards': recent_cards,
        'total_invoices': total_invoices,
        'total_revenue': total_revenue,
        'pending_invoices': pending_invoices,
        'pending_amount': pending_amount,
        'total_payments': total_payments,
        'total_payments_amount': total_payments_amount,
        
        # Recent Activity
        'recent_employees': recent_employees,
        'recent_workers': recent_workers,
        'recent_vips': recent_vips,
        'recent_documents': recent_documents,
        'recent_invoices': recent_invoices,
        
        # Analytical Data
        'department_stats': department_stats,
        'building_stats': building_stats,
        'document_type_stats': document_type_stats,
        'worker_status_stats': worker_status_stats,
        'vip_type_stats': vip_type_stats,
        'invoice_status_stats': invoice_status_stats,
        
        # Probation & Alerts
        'active_probations': active_probations,
        'probations_ending_soon': probations_ending_soon,
        'unread_notifications': unread_notifications,
        'recent_notifications': recent_notifications,
        
        # System Health
        'people_activity_rate': round(people_activity_rate, 1),
        'document_processing_rate': round(document_processing_rate, 1),
        'invoice_collection_rate': round(invoice_collection_rate, 1),
        
        # UI Data
        'quick_actions': quick_actions,
        'total_people': total_people,
        'active_people': active_people,
    }
    
    return render(request, 'dashboard/home.html', context)

@login_required
@manager_or_admin_required("Settings")
def settings_view(request):
    """Settings page with all configuration options in a single alphabetically sorted grid."""
    
    user = request.user

    # Get user's active role assignment if it exists
    try:
        role_assignment = UserRoleAssignment.objects.get(user=user, is_active=True)
    except UserRoleAssignment.DoesNotExist:
        role_assignment = None

    # All settings items in one flat list
    all_items = []
    
    # Company Management
    all_items.append({
        'name': 'Company Profile',
        'description': 'Edit company information and details',
        'url': 'company:current_company',
        'icon': 'bi-building-gear'
    })
    
    # Human Resources Configuration
    all_items.extend([
        {
            'name': 'Employee Departments',
            'description': 'Manage HR organizational departments',
            'url': 'hr:department_list',
            'icon': 'bi-diagram-2'
        },
        {
            'name': 'Employee Positions',
            'description': 'Manage employee job positions and roles',
            'url': 'hr:position_list',
            'icon': 'bi-person-badge'
        },
    ])
    
    # Infrastructure Configuration (Master Data)
    all_items.extend([
        {
            'name': 'Zones',
            'description': 'Manage work zones and areas',
            'url': 'zone:zone_list',
            'icon': 'bi-geo-alt'
        },
        {
            'name': 'Buildings',
            'description': 'Manage building information',
            'url': 'zone:building_list',
            'icon': 'bi-building'
        },
        {
            'name': 'Floors',
            'description': 'Manage floor layouts',
            'url': 'zone:floor_list',
            'icon': 'bi-layers'
        },
        {
            'name': 'Worker Departments',
            'description': 'Manage worker organizational departments',
            'url': 'zone:worker_department_list',
            'icon': 'bi-diagram-3'
        },
        {
            'name': 'Worker Positions',
            'description': 'Manage worker job positions and levels',
            'url': 'zone:worker_position_list',
            'icon': 'bi-person-workspace'
        },
        
    ])
    
    # Services Configuration
    all_items.append({
        'name': 'Billing Services',
        'description': 'Manage billing services and pricing',
        'url': 'billing:service_list',
        'icon': 'bi-receipt'
    })

    # Reference Data Management
    all_items.append({
        'name': 'Nationalities',
        'description': 'Manage country and nationality data',
        'url': 'nationality_list',
        'icon': 'bi-globe'
    })
    
    # User Management (check permissions)
    print("role_assignment.role", role_assignment.role.name)
    if request.user.is_superuser or role_assignment.role.name == "Manager":
        all_items.append({
            'name': 'Users',
            'description': 'Manage user accounts and assignments',
            'url': 'user_management:user_list',
            'icon': 'bi-people-fill'
        })

    # if request.user.has_perm('user_management.view_role'):
    if request.user.is_superuser or (role_assignment and role_assignment.role.name == "Manager"):
        all_items.append({
            'name': 'Roles',
            'description': 'Manage user roles and permissions',
            'url': 'user_management:role_list',
            'icon': 'bi-shield-check'
        })
    
    # System Configuration
    # if request.user.has_perm('audit_management.view_audittrail'):
    if request.user.is_superuser or (role_assignment and role_assignment.role.name == "Manager"):
        all_items.extend([
            {
                'name': 'Audit Logs',
                'description': 'System audit logs and monitoring',
                'url': '/audit/',
                'icon': 'bi-shield-lock',
                'direct_url': True
            }
        ])

    
    # Admin Tools (staff only)
    if request.user.is_superuser:
        all_items.append({
            'name': 'Super Admin',
            'description': 'Full system administration panel',
            'url': '/admin/',
            'icon': 'bi-tools',
            'external': True
        })
    
    # Sort all items alphabetically by name
    all_items.sort(key=lambda x: x['name'])
    
    context = {
        'settings_items': all_items,
        'role_assignment':role_assignment
    }
    
    return render(request, 'dashboard/settings.html', context)