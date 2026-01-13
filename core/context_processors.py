from django.apps import apps
from django.contrib.auth.models import Permission
from django.contrib.contenttypes.models import ContentType
from django.urls import reverse, NoReverseMatch
from django.contrib.admin.sites import site
from django.utils import timezone
from datetime import timedelta
from django_tenants.utils import get_tenant_model
import logging
import time
import os

logger = logging.getLogger(__name__)


def user_role_context(request):
    """
    Context processor to provide user role information to all templates.
    """
    if not request.user.is_authenticated:
        return {
            'user_is_manager_or_admin': False,
            'user_role_name': None
        }
    
    # Check if user is superuser
    if request.user.is_superuser:
        return {
            'user_is_manager_or_admin': True,
            'user_role_name': 'Superuser'
        }
    
    # Check user's role assignment
    try:
        from user_management.models import UserRoleAssignment
        role_assignment = UserRoleAssignment.objects.get(
            user=request.user,
            is_active=True
        )
        is_manager_or_admin = role_assignment.role.name in ["Manager", "Admin"]
        return {
            'user_is_manager_or_admin': is_manager_or_admin,
            'user_role_name': role_assignment.role.name
        }
    except:
        return {
            'user_is_manager_or_admin': False,
            'user_role_name': None
        }


def tenant_context(request):
    """
    Context processor to provide tenant information to all templates.
    Makes tenant name and system title available globally.
    """
    try:
        # Skip during migrations and when database is not ready
        from django.db import connection
        try:
            with connection.cursor() as cursor:
                cursor.execute("SELECT 1 LIMIT 1")
        except:
            # Database not ready (during migrations, etc.)
            return {
                'tenant_name': 'LYP',
                'system_title': 'LYP Management System',
                'tenant': None
            }
        
        if hasattr(request, 'tenant') and request.tenant:
            tenant_name = request.tenant.name
            system_title = f"{tenant_name} Management System"
            return {
                'tenant_name': tenant_name,
                'system_title': system_title,
                'tenant': request.tenant
            }
        else:
            # Fallback for public schema or when no tenant is available
            return {
                'tenant_name': 'LYP',
                'system_title': 'LYP Management System',
                'tenant': None
            }
    except Exception as e:
        logger.error(f"Error in tenant_context processor: {e}")
        return {
            'tenant_name': 'LYP',
            'system_title': 'LYP Management System',
            'tenant': None
        }


def sidebar_menu(request):
    """
    Context processor to generate a simple, user-focused sidebar menu
    with essential features easily accessible.
    """
    if not request.user.is_authenticated:
        return {'sidebar_menu': None}
    
    # Skip during migrations and when database is not ready
    try:
        from django.db import connection
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1 FROM auth_permission LIMIT 1")
    except:
        # Database not ready (during migrations, etc.)
        return {'sidebar_menu': None}
    
    menu_items = []
    
    # MAIN SECTIONS (Core functionality - always visible)
    
    # 1. Operations (Daily tasks)
    operations_items = []
    operations_custom_items = [
        {'name': 'Entry', 'icon': 'bi-person-plus', 'url_name': 'zone:worker_create', 'permission': 'zone.add_worker'},
        {'name': 'Probation', 'icon': 'bi-hourglass', 'url_name': 'zone:probation_list', 'permission': 'zone.view_workerprobationperiod'},
        {'name': 'ID Cards', 'icon': 'bi-credit-card', 'url_name': 'cards:id_cards_dashboard', 'permission': 'hr.view_idcard'},
        {'name': 'Documents', 'icon': 'bi-file-earmark-text', 'url_name': 'document_tracking:submission_list', 'permission': 'zone.view_document'},
        {'name': 'Billing', 'icon': 'bi-receipt', 'url_name': 'billing:dashboard', 'permission': 'billing.view_invoice'},
        {'name': 'E-Forms', 'icon': 'bi-list-check', 'url_name': 'eform:operations_dashboard', 'permission': 'eform.view_form'},
    ]
    
    # Add URLs for operations items (with permission checks)
    try:
        for custom_config in operations_custom_items:
            # Check permission if specified
            if 'permission' in custom_config:
                if not request.user.has_perm(custom_config['permission']):
                    continue  # Skip this item if user doesn't have permission
            
            if 'url_name' in custom_config:
                try:
                    custom_config['url'] = reverse(custom_config['url_name'])
                    operations_items.append(custom_config)
                except NoReverseMatch:
                    pass
        
        # Add active state detection for operations items
        for item in operations_items:
            item['is_active'] = False
            
            if 'url' in item:
                current_path = request.path
                
                # Simple path match for most operations items
                if current_path == item['url']:
                    item['is_active'] = True
                # Special case: highlight "Entry" when on worker create page
                elif item['name'] == 'Entry' and current_path.endswith('/workers/create/'):
                    item['is_active'] = True
        
        if operations_items:
            operations_section = {
                'name': 'Operations',
                'icon': 'bi-clipboard-check',
                'priority': 'main',
                'items': operations_items,
                'subsections': []
            }
            menu_items.append(operations_section)
    except:
        pass
    
    # 2. People Management
    people_items = []
    people_custom_items = [
        {'name': 'Workers', 'icon': 'bi-person-gear', 'url': '/zone/workers/?search=&position=&zone=&building=&status=&worker_type=worker', 'permission': 'zone.view_worker'},
        {'name': 'VIPs', 'icon': 'bi-star-fill', 'url': '/zone/workers/?search=&position=&zone=&building=&status=&worker_type=vip', 'permission': 'zone.view_worker'},
        {'name': 'Employees', 'icon': 'bi-person-circle', 'url_name': 'hr:employee_list', 'permission': 'hr.view_employee'},
    ]
    
    # Add URLs for people items (with permission checks)
    try:
        for custom_config in people_custom_items:
            # Check permission if specified
            if 'permission' in custom_config:
                if not request.user.has_perm(custom_config['permission']):
                    continue  # Skip this item if user doesn't have permission
            
            if 'url_name' in custom_config:
                try:
                    custom_config['url'] = reverse(custom_config['url_name'])
                    people_items.append(custom_config)
                except NoReverseMatch:
                    pass
            elif 'url' in custom_config:
                # Direct URL provided (like for filtered worker lists)
                people_items.append(custom_config)
        
        # Add active state detection for each menu item
        for item in people_items:
            item['is_active'] = False
            
            if 'url' in item:
                current_path = request.path
                current_params = request.GET
                
                # Parse the item URL to get path and parameters
                from urllib.parse import urlparse, parse_qs
                parsed_url = urlparse(item['url'])
                item_path = parsed_url.path
                item_params = parse_qs(parsed_url.query)
                
                # Check if paths match
                if current_path == item_path:
                    # For worker list pages, check specific parameters
                    if item_path.endswith('/workers/'):
                        worker_type_param = current_params.get('worker_type')
                        if worker_type_param:
                            worker_type_value = worker_type_param[0] if worker_type_param else ''
                        else:
                            worker_type_value = ''
                        
                        # Match based on worker_type parameter
                        if item['name'] == 'Workers' and worker_type_value == 'worker':
                            item['is_active'] = True
                        elif item['name'] == 'VIPs' and worker_type_value == 'vip':
                            item['is_active'] = True
                        elif item['name'] == 'Workers' and (not worker_type_value or worker_type_value == ''):
                            # Default to Workers when no worker_type is specified
                            item['is_active'] = True
                    else:
                        # For other pages, simple path match is enough
                        item['is_active'] = True
                
        
        if people_items:
            people_section = {
                'name': 'People',
                'icon': 'bi-people',
                'priority': 'main',
                'items': people_items,
                'subsections': []
            }
            menu_items.append(people_section)
    except:
        pass
    
    # 3. Reports (Analytics)
    reports_items = []
    reports_custom_items = [
        {'name': 'HR Reports', 'icon': 'bi-people-fill', 'url_name': 'hr:reporting','permission': 'hr.view_worker'},
        {'name': 'Worker', 'icon': 'bi-building', 'url_name': 'hr:worker_reports_dashboard', 'permission': 'zone.view_worker'},
    ]
    
    # Add URLs for reports items

    try:
        for custom_config in reports_custom_items:
            # Check permission if specified
            if 'permission' in custom_config:
                if not request.user.has_perm(custom_config['permission']):
                    continue  # Skip this item if user doesn't have permission
            
            if 'url_name' in custom_config:
                try:
                    custom_config['url'] = reverse(custom_config['url_name'])
                    reports_items.append(custom_config)
                except NoReverseMatch:
                    pass
        
        # Add active state detection for operations items
        for item in reports_items:
            item['is_active'] = False
            
            if 'url' in item:
                current_path = request.path
                
                # Simple path match for most operations items
                if current_path == item['url']:
                    item['is_active'] = True
                # Special case: highlight "Entry" when on worker create page
                elif item['name'] == 'Entry' and current_path.endswith('/workers/create/'):
                    item['is_active'] = True
        
        if reports_items:
            reports_section = {
                       'name': 'Reports',
                'icon': 'bi-graph-up',
                'priority': 'main',
                'items': reports_items,
                'subsections': []
            }
            menu_items.append(reports_section)
    except:
        pass
    
    # Master Data section removed - items are now available in the Settings page
    
    # SETTINGS SECTION (Simplified single menu item)
    settings_items = []
    settings_custom_items = [
        {'name': 'Settings', 'icon': 'bi-gear', 'url_name': 'dashboard:settings'},
    ]
    
    try:
        # Check if user is manager or admin
        is_manager_or_admin = False
        if request.user.is_superuser:
            is_manager_or_admin = True
        else:
            try:
                from user_management.models import UserRoleAssignment
                role_assignment = UserRoleAssignment.objects.get(
                    user=request.user,
                    is_active=True
                )
                if role_assignment.role.name in ["Manager", "Admin"]:
                    is_manager_or_admin = True
            except:
                pass
        
        if not is_manager_or_admin:
            # Skip settings menu for non-manager/admin users
            settings_items = []
        else:
            for custom_config in settings_custom_items:
                if 'url_name' in custom_config:
                    try:
                        custom_config['url'] = reverse(custom_config['url_name'])
                        settings_items.append(custom_config)
                    except NoReverseMatch:
                        pass
        
        # Add active state detection for operations items
        for item in settings_items:
            item['is_active'] = False
            
            if 'url' in item:
                current_path = request.path
                
                # Simple path match for most operations items
                if current_path == item['url']:
                    item['is_active'] = True
                # Special case: highlight "Entry" when on worker create page
                elif item['name'] == 'Entry' and current_path.endswith('/workers/create/'):
                    item['is_active'] = True
        
        if settings_items:
            settings_section = {
                'name': 'Settings',
                'icon': 'bi-gear',
                'priority': 'main',
                'items': settings_items,
                'subsections': []
            }
            menu_items.append(settings_section)
    except:
        pass

    
    
    return {'sidebar_menu': menu_items}

def notifications_context(request):
    """Add user notifications to templates"""
    if not request.user.is_authenticated:
        return {}
    
    # Skip during migrations and when database is not ready
    try:
        from django.db import connection
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1 LIMIT 1")
    except:
        # Database not ready (during migrations, etc.)
        return {
            'user_notifications': [],
            'critical_notifications': [],
            'unread_notifications_count': 0,
            'notification_summary': {},
            'has_critical_notifications': False,
        }
    
    try:
        from core.models import Notification
        
        # Get unread notifications for the current user
        unread_notifications = Notification.objects.filter(
            recipient=request.user,
            is_read=False,
            is_dismissed=False
        ).exclude(
            expires_at__lt=timezone.now()
        ).order_by('-created_at')[:10]
        
        # Get critical notifications (high priority, recent)
        critical_notifications = Notification.objects.filter(
            recipient=request.user,
            priority__in=['critical', 'high'],
            is_dismissed=False,
            created_at__gte=timezone.now() - timedelta(days=7)
        ).exclude(
            expires_at__lt=timezone.now()
        ).order_by('-created_at')[:5]
        
        # Count unread notifications
        unread_count = unread_notifications.count()
        
        # Get notification summary by type
        notification_summary = {}
        for notification in unread_notifications:
            notification_type = notification.notification_type
            if notification_type not in notification_summary:
                notification_summary[notification_type] = 0
            notification_summary[notification_type] += 1
        
        return {
            'user_notifications': unread_notifications,
            'critical_notifications': critical_notifications,
            'unread_notifications_count': unread_count,
            'notification_summary': notification_summary,
            'has_critical_notifications': critical_notifications.exists(),
        }
        
    except Exception as e:
        logger.error(f"Error in notifications_context context processor: {str(e)}")
        return {
            'user_notifications': [],
            'critical_notifications': [],
            'unread_notifications_count': 0,
            'notification_summary': {},
            'has_critical_notifications': False,
        }


def build_time_context(request):
    """Add build time information for dev environment identification"""
    try:
        # Get the server start time (approximation of build time)
        build_timestamp = time.time()
        build_time = timezone.now().strftime("%Y-%m-%d %H:%M:%S")
        
        # Check environment settings
        from django.conf import settings
        is_dev = getattr(settings, 'DEV_ENV', False)
        show_footer = getattr(settings, 'SHOW_ENV_FOOTER', False)
        
        return {
            'build_time': build_time,
            'build_timestamp': build_timestamp,
            'is_dev_env': is_dev,
            'show_env_footer': show_footer,
            'env_name': 'Development' if is_dev else 'Production'
        }
    except Exception as e:
        logger.error(f"Error in build_time_context: {e}")
        return {
            'build_time': '',
            'build_timestamp': 0,
            'is_dev_env': False,
            'show_env_footer': False,
            'env_name': 'Unknown'
        }
