# admin config for employees
from django.contrib import admin
from .models import (Department, Position, Employee, EmployeeDocument, EmployeeHistory, 
                    ProbationPeriod, ProbationExtension)

@admin.register(Department)
class DepartmentAdmin(admin.ModelAdmin):
    list_display = ('name', 'code', 'parent', 'created_at')
    list_filter = ('parent',)
    search_fields = ('name', 'code', 'description')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('parent',)

@admin.register(Position)
class PositionAdmin(admin.ModelAdmin):
    list_display = ('name', 'code', 'department', 'level')
    list_filter = ('department', 'level')
    search_fields = ('name', 'code', 'description')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('department',)

@admin.register(Employee)
class EmployeeAdmin(admin.ModelAdmin):
    list_display = ('employee_id', 'first_name', 'last_name', 'employment_status')
    list_filter = ('employment_status', 'gender')
    search_fields = ('employee_id', 'first_name', 'last_name', 'email', 'phone_number')
    readonly_fields = ('employee_id', 'created_at', 'updated_at')
    raw_id_fields = ()
    
    fieldsets = (
        ('Employee Information', {
            'fields': ('employee_id',)
        }),
        ('Basic Information', {
            'fields': ('first_name', 'last_name', 'photo', 'gender', 'date_of_birth', 'nationality')
        }),
        ('Contact Information', {
            'fields': ('phone_number', 'email', 'address', 'emergency_contact_name', 
                      'emergency_contact_phone')
        }),
        ('Employment Information', {
            'fields': ('employment_status', 'hire_date', 'end_date')
        }),
        ('Notes', {
            'fields': ('notes',)
        }),
        ('System Information', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(EmployeeDocument)
class EmployeeDocumentAdmin(admin.ModelAdmin):
    list_display = ('employee', 'document_type', 'document_number', 'issue_date', 'expiry_date')
    list_filter = ('document_type', 'issue_date', 'expiry_date')
    search_fields = ('employee__first_name', 'employee__last_name', 'document_number')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('employee',)
    date_hierarchy = 'issue_date'

@admin.register(EmployeeHistory)
class EmployeeHistoryAdmin(admin.ModelAdmin):
    list_display = ('employee', 'event_type', 'date')
    list_filter = ('event_type', 'date')
    search_fields = ('employee__first_name', 'employee__last_name', 'description')
    readonly_fields = ('created_at',)
    raw_id_fields = ('employee',)
    date_hierarchy = 'date'

@admin.register(ProbationPeriod)
class ProbationPeriodAdmin(admin.ModelAdmin):
    list_display = ('employee', 'start_date', 'original_end_date', 'actual_end_date', 'status')
    list_filter = ('status', 'start_date')
    search_fields = ('employee__first_name', 'employee__last_name', 'evaluation_notes')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('employee',)
    date_hierarchy = 'start_date'

    fieldsets = (
        ('Employee Information', {
            'fields': ('employee',)
        }),
        ('Probation Period', {
            'fields': ('start_date', 'original_end_date', 'actual_end_date', 'status')
        }),
        ('Evaluation', {
            'fields': ('evaluation_notes',)
        }),
        ('System Information', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

@admin.register(ProbationExtension)
class ProbationExtensionAdmin(admin.ModelAdmin):
    list_display = ('probation_period', 'extension_duration_days', 'created_at')
    list_filter = ('created_at',)
    search_fields = ('probation_period__employee__first_name', 
                    'probation_period__employee__last_name', 
                    'reason')
    readonly_fields = ('created_at', 'updated_at')
    raw_id_fields = ('probation_period',)

    fieldsets = (
        ('Probation Information', {
            'fields': ('probation_period',)
        }),
        ('Extension Details', {
            'fields': ('extension_duration_days', 'reason')
        }),
        ('System Information', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

# IDCard admin removed - use Cards app for ID card management

# IDCardRequest admin removed - use Cards app for ID card management

