# models for employees
from django.db import models
from django.core.validators import RegexValidator
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _
from django.utils import timezone
from .utils import encrypt_field, decrypt_field
from core.encryption import EncryptedCharField, EncryptedTextField, EncryptedEmailField
from core.encrypted_fields import EncryptedFileField, EncryptedImageField, FileEncryptionMixin
import uuid
import os
from datetime import date, datetime
from calendar import monthrange

def validate_image_file_extension(value):
    """Validate that the uploaded file is an image."""
    ext = os.path.splitext(value.name)[1].lower()
    valid_extensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.enc']  # Include .enc for encrypted files
    if not ext in valid_extensions:
        raise ValidationError(_('Unsupported file extension. Please upload JPG, PNG, GIF, or BMP files only.'))

def validate_image_file_size(value):
    """File size validation removed - no size limits."""
    pass

class Department(models.Model):
    name = models.CharField(_('Department Name'), max_length=100)
    code = models.CharField(_('Department Code'), max_length=20, unique=True)
    description = models.TextField(_('Description'), blank=True)
    parent = models.ForeignKey('self', on_delete=models.SET_NULL, null=True, blank=True, 
                              related_name='children', verbose_name=_('Parent Department'))
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.name} ({self.code})"

    class Meta:
        verbose_name = _('Department')
        verbose_name_plural = _('Departments')
        ordering = ['name']

class Position(models.Model):
    name = models.CharField(_('Position Name'), max_length=100)
    code = models.CharField(_('Position Code'), max_length=20, unique=True)
    department = models.ForeignKey(Department, on_delete=models.CASCADE, 
                                 related_name='positions', verbose_name=_('Department'))
    description = models.TextField(_('Description'), blank=True)
    level = models.IntegerField(_('Level'), default=1)
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.name} - {self.department.name}"

    class Meta:
        verbose_name = _('Position')
        verbose_name_plural = _('Positions')
        ordering = ['department', 'level']

class Employee(FileEncryptionMixin, models.Model):
    GENDER_CHOICES = [
        ('M', _('Male')),
        ('F', _('Female')),
        ('O', _('Other')),
    ]
    NATIONALITY_CHOICES = [
        # ASEAN
        ('KH', 'Cambodian'),
        ('TH', 'Thai'),
        ('VN', 'Vietnamese'),
        ('ID', 'Indonesian'),
        ('MY', 'Malaysian'),
        ('PH', 'Filipino'),
        ('MM', 'Myanmar'),
        ('LA', 'Laotian'),
        ('SG', 'Singaporean'),
        ('BN', 'Bruneian'),

        # East Asia
        ('CH', 'Chinese'),
        ('JP', 'Japanese'),
        ('KR', 'Korean'),
        ('TW', 'Taiwanese'),
        ('MO', 'Macanese'),
        ('MN', 'Mongolian'),

        # South Asia
        ('IN', 'Indian'),
        ('PK', 'Pakistani'),
        ('BD', 'Bangladeshi'),
        ('LK', 'Sri Lankan'),
        ('NP', 'Nepalese'),
        ('BT', 'Bhutanese'),
        ('MV', 'Maldivian'),

        # Middle East
        ('AE', 'Emirati'),
        ('SA', 'Saudi'),
        ('QA', 'Qatari'),
        ('KW', 'Kuwaiti'),
        ('BH', 'Bahraini'),
        ('OM', 'Omani'),
        ('JO', 'Jordanian'),
        ('LB', 'Lebanese'),
        ('SY', 'Syrian'),
        ('IQ', 'Iraqi'),
        ('YE', 'Yemeni'),
        ('IR', 'Iranian'),
        ('TR', 'Turkish'),

        # Europe
        ('GB', 'British'),
        ('FR', 'French'),
        ('DE', 'German'),
        ('IT', 'Italian'),
        ('ES', 'Spanish'),
        ('PT', 'Portuguese'),
        ('NL', 'Dutch'),
        ('BE', 'Belgian'),
        ('CH', 'Swiss'),
        ('SE', 'Swedish'),
        ('NO', 'Norwegian'),
        ('DK', 'Danish'),
        ('FI', 'Finnish'),
        ('RU', 'Russian'),
        ('UA', 'Ukrainian'),
        ('PL', 'Polish'),
        ('GR', 'Greek'),

        # Africa
        ('EG', 'Egyptian'),
        ('ZA', 'South African'),
        ('NG', 'Nigerian'),
        ('KE', 'Kenyan'),
        ('GH', 'Ghanaian'),
        ('ET', 'Ethiopian'),
        ('MA', 'Moroccan'),
        ('DZ', 'Algerian'),
        ('TN', 'Tunisian'),

        # Americas
        ('US', 'American'),
        ('CA', 'Canadian'),
        ('MX', 'Mexican'),
        ('BR', 'Brazilian'),
        ('AR', 'Argentine'),
        ('CL', 'Chilean'),
        ('CO', 'Colombian'),
        ('PE', 'Peruvian'),
        ('CU', 'Cuban'),

        # Oceania
        ('AU', 'Australian'),
        ('NZ', 'New Zealander'),
        ('FJ', 'Fijian'),
        ('PG', 'Papua New Guinean'),

        # Other / Generic
        ('OTHER', 'Other'),
    ]

    
    EMPLOYMENT_STATUS_CHOICES = [
        ('active', _('Active')),
        ('on_leave', _('On Leave')),
        ('suspended', _('Suspended')),
        ('terminated', _('Terminated')),
    ]

    # Employee Information
    employee_id = models.CharField(_('Employee ID'), max_length=20, unique=True, blank=True)
    
    # Basic Information
    first_name = models.CharField(_('First Name'), max_length=100)
    last_name = models.CharField(_('Last Name'), max_length=100)
    photo = EncryptedImageField(_('Photo'), upload_to='employee_photos/', blank=True, null=True,
                             validators=[validate_image_file_extension, validate_image_file_size],
                             help_text=_('Upload employee photo (JPG, PNG, GIF, BMP formats supported) - Automatically encrypted'))
    gender = models.CharField(_('Gender'), max_length=1, choices=GENDER_CHOICES)
    date_of_birth = models.DateField(_('Date of Birth'))
    nationality = models.CharField(_('Nationality'), max_length=50, choices=NATIONALITY_CHOICES)
    
    # Contact Information
    phone_regex = RegexValidator(
        regex=r'^(\+?855|0)\d{8,10}$',
        message=_("Phone number must be in Cambodia format: +855xxxxxxxx or 0xxxxxxxx (8-10 digits after prefix)")
    )
    phone_number = EncryptedCharField(_('Phone Number'), validators=[phone_regex], max_length=17, blank=True)
    email = EncryptedEmailField(_('Email'), blank=True, null=True)
    address = EncryptedTextField(_('Address'))
    emergency_contact_name = EncryptedCharField(_('Emergency Contact Name'), max_length=100)
    emergency_contact_phone = EncryptedCharField(_('Emergency Contact Phone'), validators=[phone_regex], max_length=17)
    
    # Employment Information
    department = models.ForeignKey(Department, on_delete=models.SET_NULL, 
                                 null=True, blank=True, related_name='employees',
                                 verbose_name=_('Department'))
    position = models.ForeignKey(Position, on_delete=models.SET_NULL,
                               null=True, blank=True, related_name='employees',
                               verbose_name=_('Position'))
    employment_status = models.CharField(_('Employment Status'), max_length=20, 
                                       choices=EMPLOYMENT_STATUS_CHOICES, default='active')
    hire_date = models.DateField(_('Hire Date'))
    end_date = models.DateField(_('End Date'), null=True, blank=True)
    
    # Notes
    notes = EncryptedTextField(_('Notes'), blank=True)
    
    # System Information
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.employee_id} - {self.first_name} {self.last_name}"

    class Meta:
        verbose_name = _('Employee')
        verbose_name_plural = _('Employees')
        ordering = ['employee_id']

    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}"

    @property
    def is_active(self):
        return self.employment_status == 'active'
    
    @property
    def photo_url(self):
        """Return the URL of the employee photo or a default placeholder."""
        if self.photo and self.photo.name:
            # Check if the file actually exists before serving
            import os
            try:
                if hasattr(self.photo, 'path') and os.path.exists(self.photo.path):
                    # File exists, use secure URL for encrypted photos
                    from django.urls import reverse
                    import time
                    
                    base_url = reverse('hr:serve_employee_photo', kwargs={'employee_id': self.id})
                    
                    # Add cache-busting parameter based on file modification time
                    try:
                        mtime = int(os.path.getmtime(self.photo.path))
                        return f"{base_url}?v={mtime}"
                    except (OSError, AttributeError):
                        timestamp = int(self.updated_at.timestamp()) if self.updated_at else int(time.time())
                        return f"{base_url}?v={timestamp}"
                else:
                    # File doesn't exist, fall back to default avatar
                    return '/static/images/default-avatar.svg'
            except (OSError, AttributeError, ValueError):
                # Any error accessing the file, use default avatar
                return '/static/images/default-avatar.svg'
        return '/static/images/default-avatar.svg'  # Default avatar
    
    def has_photo(self):
        """Check if the employee has a photo uploaded and the file exists."""
        if not self.photo or not self.photo.name:
            return False
        
        try:
            # Check if the file actually exists
            import os
            if hasattr(self.photo, 'path'):
                return os.path.exists(self.photo.path)
            else:
                # If no path attribute, assume the file exists (for remote storage)
                return True
        except (OSError, AttributeError, ValueError):
            # If there's any error accessing the file, consider it as not having a photo
            return False
    
    def get_nationality_display_custom(self):
        """Get the display name for nationality."""
        return dict(self.NATIONALITY_CHOICES).get(self.nationality, self.nationality)

    def save(self, *args, **kwargs):
        # Auto-generate employee_id if not provided
        if not self.employee_id:
            self.employee_id = self.generate_employee_id()
        
        # Handle photo replacement - delete old photo when new one is uploaded
        if self.pk:  # Only for existing employees (not new ones)
            try:
                old_instance = Employee.objects.get(pk=self.pk)
                # Check if photo has changed
                if old_instance.photo and old_instance.photo != self.photo:
                    # Delete the old photo file
                    import os
                    if os.path.isfile(old_instance.photo.path):
                        os.remove(old_instance.photo.path)
                        print(f"Deleted old photo: {old_instance.photo.path}")
            except Employee.DoesNotExist:
                # This shouldn't happen, but handle gracefully
                pass
            except Exception as e:
                # Log error but don't prevent saving
                print(f"Error deleting old photo: {e}")
        
        # Note: Encryption is now handled by the form to prevent unnecessary re-encryption
        # This save method is kept simple to avoid audit log issues
        super().save(*args, **kwargs)
    
    def generate_employee_id(self):
        """Generate unique Employee ID in format EMP2024001, EMP2024002, etc."""
        from django.utils import timezone
        year = timezone.now().year
        
        # Get the highest existing employee ID for this year
        last_employee = Employee.objects.filter(
            employee_id__startswith=f'EMP{year}'
        ).order_by('-employee_id').first()
        
        if last_employee:
            # Extract the sequence number and increment
            try:
                last_seq = int(last_employee.employee_id[-3:])
                new_seq = last_seq + 1
            except (ValueError, IndexError):
                new_seq = 1
        else:
            new_seq = 1
        
        return f'EMP{year}{new_seq:03d}'



    @property 
    def current_id_card(self):
        """Get the most recent/current ID card for this employee."""
        return self.employee_id_cards.order_by('-created_at').first()
    
    @property
    def id_card_status(self):
        """Get the status of employee's current ID card."""
        card = self.current_id_card
        if card:
            return card.status
        return None
    
    @property
    def has_delivered_id_card(self):
        """Check if employee has a delivered ID card."""
        return self.employee_id_cards.filter(status='delivered').exists()
    
    @property
    def id_card_info(self):
        """Get comprehensive ID card information for display."""
        card = self.current_id_card
        if not card:
            return {
                'status': 'no_card',
                'display': 'No Card',
                'card_number': None,
                'badge_class': 'status-no-card'
            }
        
        status_display_map = {
            'pending': {'display': 'Pending', 'badge_class': 'status-pending'},
            'approved': {'display': 'Approved', 'badge_class': 'status-approved'},
            'printed': {'display': 'Printed', 'badge_class': 'status-printed'},
            'delivered': {'display': 'Delivered', 'badge_class': 'status-delivered'},
            'active': {'display': 'Active', 'badge_class': 'status-active'},
            'expired': {'display': 'Expired', 'badge_class': 'status-expired'},
            'lost': {'display': 'Lost', 'badge_class': 'status-lost'},
            'damaged': {'display': 'Damaged', 'badge_class': 'status-damaged'},
        }
        
        status_info = status_display_map.get(card.status, {
            'display': card.get_status_display(),
            'badge_class': f'status-{card.status}'
        })
        
        return {
            'status': card.status,
            'display': status_info['display'],
            'card_number': card.card_number,
            'badge_class': status_info['badge_class']
        }
    
    def delete(self, *args, **kwargs):
        """Custom delete method to remove physical files and cleanup related records when employee is deleted."""
        import os
        import logging
        from django.db import transaction
        from django.db.models.signals import post_save, post_delete
        
        logger = logging.getLogger(__name__)
        
        # Set a flag to indicate we're deleting an employee
        setattr(self, '_being_deleted', True)
        
        # Store employee info for logging
        employee_id = self.employee_id
        full_name = self.full_name
        
        with transaction.atomic():
            # Import signal handlers
            try:
                from .signals import (
                    employee_post_save_change_history, employee_post_delete_change_history,
                    employee_document_post_save_change_history, employee_document_post_delete_change_history,
                    probation_period_post_save_change_history, id_card_request_post_save_change_history
                )
                
                # Disconnect all signals that could create EmployeeChangeHistory
                signals_to_disconnect = [
                    (post_save, employee_post_save_change_history, Employee),
                    (post_delete, employee_post_delete_change_history, Employee),
                    (post_save, employee_document_post_save_change_history, EmployeeDocument),
                    (post_delete, employee_document_post_delete_change_history, EmployeeDocument),
                    (post_save, probation_period_post_save_change_history, ProbationPeriod),
                    (post_save, id_card_request_post_save_change_history, IDCardRequest),
                ]
            except ImportError:
                # If signals can't be imported, just proceed without disconnecting
                signals_to_disconnect = []
            
            disconnected_signals = []
            for signal, handler, sender in signals_to_disconnect:
                try:
                    signal.disconnect(handler, sender=sender)
                    disconnected_signals.append((signal, handler, sender))
                except Exception:
                    # Signal might not be connected
                    pass
            
            try:
                # Delete employee photo file if it exists
                if self.photo and hasattr(self.photo, 'path'):
                    try:
                        if os.path.exists(self.photo.path):
                            os.remove(self.photo.path)
                            logger.info(f"Deleted photo file for employee {employee_id}")
                    except Exception as e:
                        logger.warning(f"Could not delete photo file for employee {employee_id}: {e}")
                
                # Delete all document files for this employee
                for document in self.documents.all():
                    if document.document_file and hasattr(document.document_file, 'path'):
                        try:
                            if os.path.exists(document.document_file.path):
                                os.remove(document.document_file.path)
                                logger.info(f"Deleted document file for employee {employee_id}")
                        except Exception as e:
                            logger.warning(f"Could not delete document file for employee {employee_id}: {e}")
                
                # Manually delete all related EmployeeChangeHistory records before deleting employee
                try:
                    change_history_count = EmployeeChangeHistory.objects.filter(employee=self).count()
                    if change_history_count > 0:
                        EmployeeChangeHistory.objects.filter(employee=self).delete()
                        logger.info(f"Deleted {change_history_count} change history records for employee {employee_id}")
                except Exception as e:
                    logger.warning(f"Could not delete change history for employee {employee_id}: {e}")
                
                # Call the parent delete method to handle database deletion
                super().delete(*args, **kwargs)
                
                # Log the successful deletion
                logger.info(f"Successfully deleted employee: {employee_id} - {full_name}")
                
            finally:
                # Reconnect all signals
                for signal, handler, sender in disconnected_signals:
                    try:
                        signal.connect(handler, sender=sender)
                    except Exception as e:
                        logger.warning(f"Could not reconnect signal {handler.__name__}: {e}")

class EmployeeDocument(FileEncryptionMixin, models.Model):
    DOCUMENT_TYPES = [
        ('id_card', _('ID Card')),
        ('certificate', _('Certificate')),
        ('other', _('Other')),
    ]
    
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, 
                               related_name='documents', verbose_name=_('Employee'))
    document_type = models.CharField(_('Document Type'), max_length=20, choices=DOCUMENT_TYPES)
    document_number = models.CharField(_('Document Number'), max_length=50)
    issue_date = models.DateField(_('Issue Date'))
    expiry_date = models.DateField(_('Expiry Date'))
    issuing_authority = models.CharField(_('Issuing Authority'), max_length=100)
    document_file = EncryptedFileField(_('Document File'), upload_to='employee_documents/')
    notes = models.TextField(_('Notes'), blank=True)
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.employee} - {self.get_document_type_display()}"
    
    def delete(self, *args, **kwargs):
        """Custom delete method to remove physical document file when document is deleted."""
        import os
        
        # Delete document file if it exists
        if self.document_file and hasattr(self.document_file, 'path'):
            try:
                if os.path.exists(self.document_file.path):
                    os.remove(self.document_file.path)
            except Exception as e:
                # Log the error but don't prevent deletion
                import logging
                logger = logging.getLogger(__name__)
                logger.warning(f"Could not delete document file for employee {self.employee.employee_id}: {e}")
        
        # Call the parent delete method to handle database deletion
        super().delete(*args, **kwargs)

    class Meta:
        verbose_name = _('Employee Document')
        verbose_name_plural = _('Employee Documents')
        ordering = ['-issue_date']

class EmployeeHistory(models.Model):
    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, 
                               related_name='history', verbose_name=_('Employee'))
    event_type = models.CharField(_('Event Type'), max_length=50)
    description = models.TextField(_('Description'))
    date = models.DateField(_('Date'))
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)

    def __str__(self):
        return f"{self.employee} - {self.event_type}"

    class Meta:
        verbose_name = _('Employee History')
        verbose_name_plural = _('Employee History')
        ordering = ['-date']

class EmployeeChangeHistory(models.Model):
    ACTION_CHOICES = [
        ('created', 'Created'),
        ('updated', 'Updated'),
        ('deleted', 'Deleted'),
        ('status_changed', 'Status Changed'),
        ('photo_updated', 'Photo Updated'),
        ('document_added', 'Document Added'),
        ('document_removed', 'Document Removed'),
        ('probation_started', 'Probation Started'),
        ('probation_extended', 'Probation Extended'),
        ('probation_completed', 'Probation Completed'),
        ('id_card_requested', 'ID Card Requested'),
        ('id_card_issued', 'ID Card Issued'),
        ('employment_ended', 'Employment Ended'),
    ]
    
    employee = models.ForeignKey(Employee, on_delete=models.SET_NULL, related_name='change_history', null=True, blank=True)
    action = models.CharField(max_length=20, choices=ACTION_CHOICES)
    field_name = models.CharField(max_length=100, blank=True, null=True)
    old_value = models.TextField(blank=True, null=True)
    new_value = models.TextField(blank=True, null=True)
    changed_by = models.CharField(max_length=150, blank=True, null=True)
    ip_address = models.GenericIPAddressField(blank=True, null=True)
    user_agent = models.CharField(max_length=500, blank=True, null=True)
    timestamp = models.DateTimeField(auto_now_add=True)
    additional_info = models.JSONField(blank=True, null=True)
    
    def __str__(self):
        return f"{self.employee} - {self.get_action_display()} ({self.timestamp})"
    
    class Meta:
        verbose_name = _('Employee Change History')
        verbose_name_plural = _('Employee Change History')
        ordering = ['-timestamp']
        indexes = [
            models.Index(fields=['employee', '-timestamp']),
            models.Index(fields=['action', '-timestamp']),
        ]

class ProbationPeriod(models.Model):
    STATUS_CHOICES = [
        ('active', _('Active')),
        ('completed', _('Completed')),
        ('extended', _('Extended')),
        ('failed', _('Failed')),
    ]

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE, 
                               related_name='probation_periods', verbose_name=_('Employee'))
    start_date = models.DateField(_('Start Date'))
    original_end_date = models.DateField(_('Original End Date'))
    actual_end_date = models.DateField(_('Actual End Date'), null=True, blank=True)
    status = models.CharField(_('Status'), max_length=20, choices=STATUS_CHOICES, default='active')
    evaluation_notes = models.TextField(_('Evaluation Notes'), blank=True)
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.employee} - {self.start_date} to {self.actual_end_date or self.original_end_date}"

    class Meta:
        verbose_name = _('Probation Period')
        verbose_name_plural = _('Probation Periods')
        ordering = ['-start_date']

class ProbationExtension(models.Model):
    probation_period = models.ForeignKey(ProbationPeriod, on_delete=models.CASCADE,
                                       related_name='extensions', verbose_name=_('Probation Period'))
    extension_duration_days = models.IntegerField(_('Extension Duration (Days)'))
    reason = models.TextField(_('Reason for Extension'))
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.probation_period} - {self.extension_duration_days} days extension"

    class Meta:
        verbose_name = _('Probation Extension')
        verbose_name_plural = _('Probation Extensions')
        ordering = ['-created_at']

    def save(self, *args, **kwargs):
        if not self.probation_period.actual_end_date:
            # Update the actual end date of the probation period
            from datetime import timedelta
            self.probation_period.actual_end_date = (
                self.probation_period.original_end_date + timedelta(days=self.extension_duration_days)
            )
            self.probation_period.status = 'extended'
            self.probation_period.save()
        super().save(*args, **kwargs)

class IDCard(models.Model):
    CARD_TYPE_CHOICES = [
        ('regular', _('Regular')),
        ('temporary', _('Temporary')),
        ('visitor', _('Visitor')),
    ]

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE,
                               related_name='id_cards', verbose_name=_('Employee'))
    card_number = models.CharField(_('Card Number'), max_length=50, unique=True)
    card_type = models.CharField(_('Card Type'), max_length=20, choices=CARD_TYPE_CHOICES, default='regular')
    issue_date = models.DateField(_('Issue Date'))
    expiry_date = models.DateField(_('Expiry Date'))
    qr_code = models.CharField(_('QR Code'), max_length=255, unique=True)
    barcode = models.CharField(_('Barcode'), max_length=255, unique=True)
    is_active = models.BooleanField(_('Is Active'), default=True)
    card_request = models.OneToOneField('IDCardRequest', on_delete=models.SET_NULL, null=True,
                                      related_name='issued_card', verbose_name=_('Card Request'))
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.employee} - {self.card_number} ({self.get_card_type_display()})"

    class Meta:
        verbose_name = _('ID Card')
        verbose_name_plural = _('ID Cards')
        ordering = ['-issue_date']

    def save(self, *args, **kwargs):
        if not self.card_number:
            # Generate a unique card number
            self.card_number = f"CARD-{uuid.uuid4().hex[:8].upper()}"
        if not self.qr_code:
            # Generate QR code data
            self.qr_code = f"QR-{uuid.uuid4().hex}"
        if not self.barcode:
            # Generate barcode data
            self.barcode = f"BAR-{uuid.uuid4().hex}"
        super().save(*args, **kwargs)

    @property
    def is_expired(self):
        return self.expiry_date < timezone.now().date()

    @property
    def days_until_expiry(self):
        return (self.expiry_date - timezone.now().date()).days

class IDCardRequest(models.Model):
    REQUEST_TYPE_CHOICES = [
        ('new', _('New ID Card')),
        ('replacement', _('Replacement')),
        ('renewal', _('Renewal')),
    ]

    STATUS_CHOICES = [
        ('pending', _('Pending')),
        ('approved', _('Approved')),
        ('printing', _('Printing')),
        ('ready', _('Ready for Pickup')),
        ('delivered', _('Delivered')),
        ('cancelled', _('Cancelled')),
    ]

    REPLACEMENT_REASON_CHOICES = [
        ('lost', _('Lost')),
        ('damaged', _('Damaged')),
        ('stolen', _('Stolen')),
        ('expired', _('Expired')),
        ('other', _('Other')),
    ]

    employee = models.ForeignKey(Employee, on_delete=models.CASCADE,
                               related_name='id_card_requests', verbose_name=_('Employee'))
    request_type = models.CharField(_('Request Type'), max_length=20, choices=REQUEST_TYPE_CHOICES)
    status = models.CharField(_('Status'), max_length=20, choices=STATUS_CHOICES, default='pending')
    replacement_reason = models.CharField(_('Replacement Reason'), max_length=20, 
                                        choices=REPLACEMENT_REASON_CHOICES, null=True, blank=True)
    request_date = models.DateField(_('Request Date'), auto_now_add=True)
    approved_date = models.DateField(_('Approved Date'), null=True, blank=True)
    printed_date = models.DateField(_('Printed Date'), null=True, blank=True)
    delivery_date = models.DateField(_('Delivery Date'), null=True, blank=True)
    validity_period_months = models.IntegerField(_('Validity Period (Months)'), default=12)
    notes = models.TextField(_('Notes'), blank=True)
    created_at = models.DateTimeField(_('Created At'), auto_now_add=True)
    updated_at = models.DateTimeField(_('Updated At'), auto_now=True)

    def __str__(self):
        return f"{self.employee} - {self.get_request_type_display()} ({self.get_status_display()})"

    class Meta:
        verbose_name = _('ID Card Request')
        verbose_name_plural = _('ID Card Requests')
        ordering = ['-request_date']

    def save(self, *args, **kwargs):
        # Update status dates based on status changes
        if self.status == 'approved' and not self.approved_date:
            self.approved_date = timezone.now().date()
        elif self.status == 'printing' and not self.printed_date:
            self.printed_date = timezone.now().date()
        elif self.status == 'delivered' and not self.delivery_date:
            self.delivery_date = timezone.now().date()
        super().save(*args, **kwargs)