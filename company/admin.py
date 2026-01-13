from django.contrib import admin
from django.utils.html import format_html
from django.urls import reverse
from .models import Group, Company, Domain
@admin.register(Group)
class GroupAdmin(admin.ModelAdmin):
    list_display = ('name', 'headquarters', 'total_companies', 'active_companies', 'is_active', 'created_at')
    list_filter = ('is_active', 'established_date', 'created_at')
    search_fields = ('name', 'headquarters', 'website', 'email')
    readonly_fields = ('created_at', 'updated_at')
    ordering = ['name']

    fieldsets = (
        ('Basic Information', {
            'fields': ('name', 'description', 'is_active')
        }),
        ('Contact Information', {
            'fields': ('headquarters', 'phone_number', 'email', 'website'),
            'classes': ('collapse',)
        }),
        ('Dates', {
            'fields': ('established_date', 'created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )

    def total_companies(self, obj):
        return obj.total_companies
    total_companies.short_description = 'Total Companies'

    def active_companies(self, obj):
        return obj.active_companies
    active_companies.short_description = 'Active Companies'


@admin.register(Company)
class CompanyAdmin(admin.ModelAdmin):
    list_display = ('name', 'group', 'company_type', 'schema_name', 'is_active')
    list_filter = ('company_type', 'is_active', 'group', 'country')
    search_fields = ('name', 'registration_number', 'tax_id', 'email', 'schema_name')
    readonly_fields = ('schema_name',)
    ordering = ['group__name', 'name']

    fieldsets = (
        ('Basic Information', {
            'fields': ('name', 'group', 'company_type', 'description', 'is_active')
        }),
        ('Registration Information', {
            'fields': ('registration_number', 'tax_id', 'established_date'),
            'classes': ('collapse',)
        }),
        ('Address Information', {
            'fields': ('address', 'city', 'state_province', 'postal_code', 'country'),
            'classes': ('collapse',)
        }),
        ('Contact Information', {
            'fields': ('phone_number', 'email', 'website'),
            'classes': ('collapse',)
        }),
        ('Tenant Information', {
            'fields': ('schema_name',),
            'classes': ('collapse',)
        }),
    )

    def get_queryset(self, request):
        return super().get_queryset(request).select_related('group')

    # User count removed - users are now tenant-specific


@admin.register(Domain)
class DomainAdmin(admin.ModelAdmin):
    list_display = ('domain', 'tenant', 'is_primary')
    list_filter = ('is_primary',)
    search_fields = ('domain', 'tenant__name')
    ordering = ['domain']

    def get_queryset(self, request):
        return super().get_queryset(request).select_related('tenant')

# UserCompanyAccess admin removed - users are now tenant-specific
# Each tenant manages its own users independently
