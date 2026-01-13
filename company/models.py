from django.db import models
from django.core.validators import RegexValidator
from django.urls import reverse
from django_tenants.models import DomainMixin, TenantMixin


class Group(models.Model):
    """
    Model representing a group that can contain multiple companies
    """
    name = models.CharField(
        max_length=200,
        unique=True,
        help_text="Name of the group"
    )
    description = models.TextField(
        blank=True,
        null=True,
        help_text="Description of the group"
    )
    established_date = models.DateField(
        blank=True,
        null=True,
        help_text="Date when the group was established"
    )
    headquarters = models.CharField(
        max_length=300,
        blank=True,
        null=True,
        help_text="Headquarters location"
    )
    website = models.URLField(
        blank=True,
        null=True,
        help_text="Group website URL"
    )
    phone_regex = RegexValidator(
        regex=r'^(\+?855|0)\d{8,10}$',
        message="Phone number must be in Cambodia format: +855xxxxxxxx or 0xxxxxxxx (8-10 digits after prefix)"
    )
    phone_number = models.CharField(
        validators=[phone_regex],
        max_length=17,
        blank=True,
        null=True,
        help_text="Contact phone number"
    )
    email = models.EmailField(
        blank=True,
        null=True,
        help_text="Contact email address"
    )
    is_active = models.BooleanField(
        default=True,
        help_text="Whether this group is currently active"
    )
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'company_group'
        verbose_name = 'Group'
        verbose_name_plural = 'Groups'
        ordering = ['name']

    def __str__(self):
        return self.name

    def get_absolute_url(self):
        return reverse('company:group_detail', kwargs={'pk': self.pk})

    @property
    def total_companies(self):
        """Return the total number of companies in this group"""
        return self.companies.count()

    @property
    def active_companies(self):
        """Return the number of active companies in this group"""
        return self.companies.filter(is_active=True).count()


class Company(TenantMixin):
    """
    Model representing a company with multi-tenant functionality enabled
    Each company gets its own database schema
    Uses django-tenant-users for global user authentication with tenant-specific permissions
    """
    COMPANY_TYPES = [
        ('corporation', 'Corporation'),
        ('llc', 'Limited Liability Company'),
        ('partnership', 'Partnership'),
        ('sole_proprietorship', 'Sole Proprietorship'),
        ('nonprofit', 'Non-Profit Organization'),
        ('government', 'Government Entity'),
        ('other', 'Other'),
    ]

    name = models.CharField(
        max_length=200,
        help_text="Name of the company"
    )
    group = models.ForeignKey(
        Group,
        on_delete=models.CASCADE,
        related_name='companies',
        help_text="The group this company belongs to"
    )
    company_type = models.CharField(
        max_length=50,
        choices=COMPANY_TYPES,
        default='corporation',
        help_text="Type of company"
    )
    registration_number = models.CharField(
        max_length=100,
        unique=True,
        blank=True,
        null=True,
        help_text="Company registration number"
    )
    tax_id = models.CharField(
        max_length=50,
        blank=True,
        null=True,
        help_text="Tax identification number"
    )
    description = models.TextField(
        blank=True,
        null=True,
        help_text="Description of the company"
    )
    company_address = models.TextField(
        blank=True,
        null=True,
        help_text="Detailed company address information"
    )
    established_date = models.DateField(
        blank=True,
        null=True,
        help_text="Date when the company was established"
    )
    address = models.TextField(
        blank=True,
        null=True,
        help_text="Company address"
    )
    city = models.CharField(
        max_length=100,
        blank=True,
        null=True,
        help_text="City where the company is located"
    )
    state_province = models.CharField(
        max_length=100,
        blank=True,
        null=True,
        help_text="State or province"
    )
    postal_code = models.CharField(
        max_length=20,
        blank=True,
        null=True,
        help_text="Postal or ZIP code"
    )
    country = models.CharField(
        max_length=100,
        default='Cambodia',
        help_text="Country where the company is located"
    )
    website = models.URLField(
        blank=True,
        null=True,
        help_text="Company website URL"
    )
    phone_regex = RegexValidator(
        regex=r'^(\+?855|0)\d{8,10}$',
        message="Phone number must be in Cambodia format: +855xxxxxxxx or 0xxxxxxxx (8-10 digits after prefix)"
    )
    phone_number = models.CharField(
        validators=[phone_regex],
        max_length=17,
        blank=True,
        null=True,
        help_text="Contact phone number"
    )
    email = models.EmailField(
        blank=True,
        null=True,
        help_text="Contact email address"
    )
    logo = models.ImageField(
        upload_to='company_logos/',
        blank=True,
        null=True,
        help_text="Company logo image"
    )
    is_active = models.BooleanField(
        default=True,
        help_text="Whether this company is currently active"
    )

    # Tenant-specific fields
    auto_create_schema = True
    auto_drop_schema = True

    class Meta:
        verbose_name = 'Company'
        verbose_name_plural = 'Companies'
        ordering = ['group__name', 'name']

    def __str__(self):
        return f"{self.name} ({self.group.name})"

    def get_absolute_url(self):
        return reverse('company:company_detail', kwargs={'pk': self.pk})

    @property
    def full_address(self):
        """Return the full formatted address"""
        address_parts = [
            self.address,
            self.city,
            self.state_province,
            self.postal_code,
            self.country
        ]
        return ', '.join([part for part in address_parts if part])

    def save(self, *args, **kwargs):
        """Override save to auto-generate schema_name from company name"""
        if not self.schema_name:
            # Generate schema name from company name (lowercase, replace spaces/special chars with underscore)
            import re
            self.schema_name = re.sub(r'[^a-zA-Z0-9]', '_', self.name.lower())
        super().save(*args, **kwargs)

    # Users are now tenant-specific, so no need for company-based user filtering


class Domain(DomainMixin):
    """
    Domain model for tenant routing
    Each company can have multiple domains pointing to their tenant schema
    """
    pass

    class Meta:
        verbose_name = 'Domain'
        verbose_name_plural = 'Domains'

    def __str__(self):
        return f"{self.domain} -> {self.tenant.name}"


# UserCompanyAccess model removed - users are now tenant-specific
# Each company has its own isolated set of users
# No need for cross-company access control
