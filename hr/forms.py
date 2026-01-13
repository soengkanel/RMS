from django import forms
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _
from django.forms import inlineformset_factory
from django.utils import timezone
from datetime import timedelta
from .models import Employee, Department, Position, EmployeeDocument
import re
import os

class SafeFileInput(forms.FileInput):
    """FileInput widget that handles missing files gracefully."""
    
    def format_value(self, value):
        """Return the file value, but handle missing files gracefully."""
        if value is None:
            return None
        
        # Check if the file exists before trying to access it
        try:
            if hasattr(value, 'path') and not os.path.exists(value.path):
                # File is missing, return None to show as empty
                return None
        except (AttributeError, OSError, ValueError):
            # Any error accessing the file, treat as missing
            return None
        
        return super().format_value(value)
    
    def value_from_datadict(self, data, files, name):
        """Get value from form data, handling missing files gracefully."""
        try:
            return super().value_from_datadict(data, files, name)
        except (OSError, ValueError):
            return None

class SafeFileField(forms.FileField):
    """FileField that handles missing files gracefully with proper validation."""
    
    widget = SafeFileInput
    
    def __init__(self, *args, **kwargs):
        # Add default validation messages
        default_error_messages = {
            'invalid': 'Please select a valid image file.',
            'required': 'Please select an image file to upload.',
            'empty': 'The uploaded file is empty.',
            'missing': 'No file was submitted.',
            'invalid_image': 'Please upload a valid image file (JPEG, PNG, GIF, or WebP).',
            'invalid_format': 'Unsupported image format. Please use JPEG, PNG, GIF, or WebP.',
        }
        
        if 'error_messages' in kwargs:
            default_error_messages.update(kwargs['error_messages'])
        kwargs['error_messages'] = default_error_messages
        
        super().__init__(*args, **kwargs)
    
    def to_python(self, data):
        """Convert data to Python object, handling missing files."""
        try:
            file = super().to_python(data)
            if file is None:
                return None
            
            # Only validate newly uploaded files (not existing files)
            # If it's a new upload, it will have TemporaryUploadedFile or InMemoryUploadedFile type
            if hasattr(file, 'content_type') and hasattr(file, 'size'):
                # Check if this is a new upload vs existing file
                from django.core.files.uploadedfile import UploadedFile
                if isinstance(file, UploadedFile):
                    # This is a new upload, validate it
                    self.validate_image_file(file)
            
            return file
        except (OSError, ValueError):
            return None
    
    def validate_image_file(self, file):
        """Validate image file type only."""
        # Check content type
        valid_types = [
            'image/jpeg', 'image/jpg', 'image/png', 
            'image/gif', 'image/webp'
        ]
        
        if file.content_type not in valid_types:
            raise ValidationError(self.error_messages['invalid_format'], code='invalid_format')
        
        # Additional validation: check if file is actually an image
        try:
            from PIL import Image
            import io
            
            # Reset file position
            file.seek(0)
            
            # Try to open as image
            try:
                with Image.open(io.BytesIO(file.read())) as img:
                    # Verify it's a valid image
                    img.verify()
            except Exception:
                raise ValidationError(self.error_messages['invalid_image'], code='invalid_image')
            finally:
                # Reset file position after reading
                file.seek(0)
                
        except ImportError:
            # PIL not available, skip advanced validation
            pass
    
    def bound_data(self, data, initial):
        """Return data bound to this field, handling missing initial files."""
        if initial:
            try:
                # Check if initial file exists
                if hasattr(initial, 'path') and not os.path.exists(initial.path):
                    initial = None
            except (AttributeError, OSError, ValueError):
                initial = None
        return super().bound_data(data, initial)

class EmployeeForm(forms.ModelForm):
    """Form for creating and updating employees."""
    
    # Override the photo field to use our safe field that handles missing files
    photo = SafeFileField(required=False, widget=SafeFileInput(attrs={'class': 'form-control', 'accept': 'image/*'}))
    
    class Meta:
        model = Employee
        fields = [
            'employee_id', 'first_name', 'last_name', 'photo', 'gender', 
            'date_of_birth', 'nationality', 'phone_number', 
            'email', 'address', 'emergency_contact_name', 'emergency_contact_phone', 
            'department', 'position', 'employment_status', 'hire_date', 'end_date', 'notes'
        ]
        widgets = {
            'employee_id': forms.TextInput(attrs={'class': 'form-control', 'placeholder': 'Auto-generated if left blank (e.g., EMP2024001)'}),
            'first_name': forms.TextInput(attrs={'class': 'form-control'}),
            'last_name': forms.TextInput(attrs={'class': 'form-control'}),
            'gender': forms.Select(attrs={'class': 'form-select'}),
            'date_of_birth': forms.DateInput(attrs={'class': 'form-control', 'type': 'date'}),
            'nationality': forms.Select(attrs={'class': 'form-select'}),
            'phone_number': forms.TextInput(attrs={'class': 'form-control'}),
            'email': forms.EmailInput(attrs={'class': 'form-control'}),
            'address': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
            'emergency_contact_name': forms.TextInput(attrs={'class': 'form-control'}),
            'emergency_contact_phone': forms.TextInput(attrs={'class': 'form-control'}),
            'department': forms.Select(attrs={'class': 'form-select'}),
            'position': forms.Select(attrs={'class': 'form-select'}),
            'employment_status': forms.Select(attrs={'class': 'form-select'}),
            'hire_date': forms.DateInput(attrs={'class': 'form-control', 'type': 'date'}),
            'end_date': forms.DateInput(attrs={'class': 'form-control', 'type': 'date'}),
            'notes': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
        }

    def __init__(self, *args, **kwargs):
        self.instance_pk = kwargs.get('instance').pk if kwargs.get('instance') else None
        super().__init__(*args, **kwargs)
        
        # Set default values for new employees
        if not self.instance.pk:  # Only for new employees (not editing existing ones)
            self.fields['hire_date'].initial = timezone.now().date()
            self.fields['nationality'].initial = 'KH'  # Set default to Cambodian
            self.fields['photo'].required = True  # Make photo required for new employees
        
        # Calculate date limits for date_of_birth (18 to 90 years old)
        today = timezone.now().date()
        min_date = today - timedelta(days=365 * 90)  # 90 years ago
        max_date = today - timedelta(days=365 * 18)  # 18 years ago
        
        # Update date_of_birth field widget with min and max dates
        self.fields['date_of_birth'].widget.attrs.update({
            'min': min_date.strftime('%Y-%m-%d'),
            'max': max_date.strftime('%Y-%m-%d'),
            'class': 'form-control date-input-hidden',
            'type': 'date',
            'style': 'display: none;'
        })
        
        # Set form field attributes for better validation and UX
        self.fields['first_name'].widget.attrs.update({
            'class': 'form-control',
            'placeholder': 'Enter first name',
            'data-validation-required': 'true',
            'minlength': '2',
            'maxlength': '50'
        })
        self.fields['last_name'].widget.attrs.update({
            'class': 'form-control', 
            'placeholder': 'Enter last name',
            'data-validation-required': 'true',
            'minlength': '2',
            'maxlength': '50'
        })
        self.fields['email'].widget.attrs.update({
            'class': 'form-control',
            'placeholder': 'Enter email address (optional)',
            'data-validation-required': 'false',
            'data-validation-type': 'email',
            'maxlength': '254'
        })
        self.fields['phone_number'].widget.attrs.update({
            'class': 'form-control',
            'placeholder': '+85581123456',
            'data-validation-type': 'phone',
            'maxlength': '20'
        })
        self.fields['emergency_contact_phone'].widget.attrs.update({
            'class': 'form-control',
            'placeholder': '+85581123456',
            'data-validation-type': 'phone',
            'maxlength': '20'
        })
        self.fields['employee_id'].widget.attrs.update({
            'placeholder': 'Auto-generated if left blank (e.g., EMP2024001)',
            'maxlength': '20'
        })
        
        # Add blank option for nationality dropdown
        self.fields['nationality'].empty_label = "Select Nationality"
        
        # Set default employment status to 'active' for new employees
        if not self.instance_pk:  # New employee (not editing existing)
            self.fields['employment_status'].initial = 'active'
        
        # Add empty label for employment status dropdown
        self.fields['employment_status'].empty_label = "Select Employment Status"
        
        # Date field attributes for enhanced validation
        self.fields['date_of_birth'].widget.attrs.update({
            'data-validation-required': 'true',
            'data-validation-type': 'date',
            'data-field-type': 'dob'
        })
        self.fields['hire_date'].widget.attrs.update({
            'data-validation-required': 'true',
            'data-validation-type': 'date',
            'data-field-type': 'hire_date'
        })
        if 'end_date' in self.fields:
            self.fields['end_date'].widget.attrs.update({
                'data-validation-type': 'date',
                'data-field-type': 'end_date',
                'data-validation-required': 'false',  # Explicitly mark as not required
                'placeholder': 'Select end date (optional)'  # Make it clear it's optional
            })
        
        
        # Make employee_id optional since it can be auto-generated
        self.fields['employee_id'].required = False
        
        # Make end_date optional
        self.fields['end_date'].required = False
        
        # Make email optional
        self.fields['email'].required = False
        


    def clean_photo(self):
        photo = self.cleaned_data.get('photo')
        # Only require photo for new employees
        if not self.instance.pk and not photo:
            raise ValidationError(_('Employee photo is required for new employees.'))
        return photo
    
    def clean_employee_id(self):
        employee_id = self.cleaned_data.get('employee_id')
        if employee_id:
            # Check if employee_id exists for other employees
            emp_qs = Employee.objects.filter(employee_id=employee_id)
            if self.instance and self.instance.pk:
                emp_qs = emp_qs.exclude(pk=self.instance.pk)
            if emp_qs.exists():
                raise ValidationError(_('Employee ID already exists.'))
        # If empty, it will be auto-generated in the model save method
        return employee_id

    def clean_email(self):
        email = self.cleaned_data.get('email')
        if email:
            # Check if email exists for other employees
            emp_qs = Employee.objects.filter(email=email)
            if self.instance and self.instance.pk:
                emp_qs = emp_qs.exclude(pk=self.instance.pk)
            if emp_qs.exists():
                raise ValidationError(_('Email already exists.'))
        return email

    def clean_phone_number(self):
        phone_number = self.cleaned_data.get('phone_number')
        if phone_number:
            # Check if phone number exists for other employees
            emp_qs = Employee.objects.filter(phone_number=phone_number)
            if self.instance and self.instance.pk:
                emp_qs = emp_qs.exclude(pk=self.instance.pk)
            if emp_qs.exists():
                raise ValidationError(_('Phone number already exists for another employee.'))
        return phone_number

    def clean_date_of_birth(self):
        date_of_birth = self.cleaned_data.get('date_of_birth')
        if date_of_birth:
            from datetime import date, timedelta
            # Calculate age
            today = date.today()
            age = today.year - date_of_birth.year - ((today.month, today.day) < (date_of_birth.month, date_of_birth.day))
            
            # Check if employee is at least 18 years old
            if age < 18:
                raise ValidationError(_('Employee must be at least 18 years old. Current age: {} years.').format(age))
            
            # Check if date is not in the future
            if date_of_birth > today:
                raise ValidationError(_('Date of birth cannot be in the future.'))
            
            # Check for maximum age limit (90 years)
            if age > 90:
                raise ValidationError(_('Employee age must be between 18 and 90 years. Current age: {} years.').format(age))
        
        return date_of_birth

    def clean_hire_date(self):
        hire_date = self.cleaned_data.get('hire_date')
        if hire_date:
            from datetime import date
            today = date.today()
            
            # Check if hire date is not in the future (allow up to 1 year ahead for planning)
            if hire_date > today:
                from datetime import timedelta
                max_future_date = today + timedelta(days=365)
                if hire_date > max_future_date:
                    raise ValidationError(_('Hire date cannot be more than 1 year in the future.'))
            
            # Check if hire date is reasonable (not too far in the past)
            if hire_date.year < 1990:
                raise ValidationError(_('Please enter a reasonable hire date.'))
        
        return hire_date

    def clean_end_date(self):
        end_date = self.cleaned_data.get('end_date')
        # End date is completely optional, no validation needed if empty
        if end_date:
            from datetime import date
            today = date.today()
            
            # Check if end date is not too far in the future (allow up to 1 year ahead)
            if end_date > today:
                from datetime import timedelta
                max_future_date = today + timedelta(days=365)
                if end_date > max_future_date:
                    raise ValidationError(_('End date cannot be more than 1 year in the future.'))
        
        return end_date

    def clean(self):
        cleaned_data = super().clean()
        
        # Date validation
        hire_date = cleaned_data.get('hire_date')
        end_date = cleaned_data.get('end_date')
        date_of_birth = cleaned_data.get('date_of_birth')
        
        if hire_date and date_of_birth:
            from datetime import date
            # Calculate age at hire date
            age_at_hire = hire_date.year - date_of_birth.year - ((hire_date.month, hire_date.day) < (date_of_birth.month, date_of_birth.day))
            if age_at_hire < 16:
                raise ValidationError({
                    'hire_date': _('Employee must be at least 16 years old at hire date (Cambodia legal working age). Age at hire would be {} years.').format(age_at_hire)
                })
                
        if hire_date and end_date and end_date <= hire_date:
            raise ValidationError(_('End date must be after hire date.'))
            
        return cleaned_data

    def save(self, commit=True):
        """Save the employee instance"""
        employee = super().save(commit=False)
        
        # Ensure employment_status is set to 'active' for new employees
        if not employee.pk and not employee.employment_status:
            employee.employment_status = 'active'
        
        if commit:
            employee.save()
            
        return employee

class EmployeeSearchForm(forms.Form):
    """Form for searching and filtering employees."""
    
    search = forms.CharField(
        max_length=100,
        required=False,
        widget=forms.TextInput(attrs={
            'class': 'w-full border border-neutral-300 rounded-lg py-1 px-2 rounded-lg text-xs placeholder:text-xs',
            'placeholder': 'Search by name, employee ID, or email...'
        })
    )
    department = forms.ModelChoiceField(
        queryset=Department.objects.all(),
        required=False,
        empty_label='All Departments',
        widget=forms.Select(attrs={'class': 'w-full border border-neutral-300 rounded-lg py-1 px-2 rounded-lg text-xs'})
    )
    employment_status = forms.ChoiceField(
        choices=[('', 'All Statuses')] + Employee.EMPLOYMENT_STATUS_CHOICES,
        required=False,
        widget=forms.Select(attrs={'class': 'w-full border border-neutral-300 rounded-lg py-1 px-2 rounded-lg text-xs'})
    )
    gender = forms.ChoiceField(
        choices=[('', 'All Genders')] + Employee.GENDER_CHOICES,
        required=False,
        widget=forms.Select(attrs={'class': 'w-full border border-neutral-300 rounded-lg py-1 px-2 rounded-lg text-xs'})
    )

class EmployeeDocumentForm(forms.ModelForm):
    """Form for employee documents."""
    
    class Meta:
        model = EmployeeDocument
        fields = [
            'document_type', 'document_number', 'issue_date', 
            'expiry_date', 'issuing_authority', 'document_file', 'notes'
        ]
        widgets = {
            'document_type': forms.Select(attrs={'class': 'form-select'}),
            'document_number': forms.TextInput(attrs={'class': 'form-control'}),
            'issue_date': forms.DateInput(attrs={'class': 'form-control', 'type': 'date'}),
            'expiry_date': forms.DateInput(attrs={'class': 'form-control', 'type': 'date'}),
            'issuing_authority': forms.TextInput(attrs={'class': 'form-control'}),
            'document_file': forms.FileInput(attrs={'class': 'form-control'}),
            'notes': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
        }

    def clean(self):
        cleaned_data = super().clean()
        issue_date = cleaned_data.get('issue_date')
        expiry_date = cleaned_data.get('expiry_date')
        
        if issue_date and expiry_date and expiry_date <= issue_date:
            raise ValidationError({
                'expiry_date': _('Expiry date must be after issue date.')
            })
            
        return cleaned_data


class EmployeeDocumentFormSet(forms.BaseInlineFormSet):
    """Custom formset for Employee documents with dynamic extra forms."""
    
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        
        # Always start with no extra forms - users can add documents via button if needed
        self.extra = 0
    
    def is_valid(self):
        """Override is_valid to allow empty formsets."""
        # Check if any forms have actual data
        has_data = False
        for form in self.forms:
            if form.has_changed():
                has_data = True
                break
        
        # If no forms have data, consider formset valid (no documents to validate)
        if not has_data:
            return True
        
        # Otherwise, use normal validation
        return super().is_valid()
    
    def save(self, commit=True):
        """Override save to handle empty formsets."""
        # Check if any forms have data
        has_data = False
        for form in self.forms:
            if form.has_changed():
                has_data = True
                break
        
        # If no forms have data, return empty list (no documents to save)
        if not has_data:
            return []
        
        # Otherwise, use normal save
        return super().save(commit=commit)


def get_employee_document_formset(extra=None):
    """Factory function to create Employee document formset with configurable extra forms."""
    
    return inlineformset_factory(
        Employee, EmployeeDocument,
        form=EmployeeDocumentForm,
        formset=EmployeeDocumentFormSet,
        extra=0,  # Always start with 0 extra forms
        can_delete=True,
        can_delete_extra=True,
        validate_min=False,  # Don't require any documents
        min_num=0,  # Minimum 0 documents required
        validate_max=False   # No max limit on documents
    )



# Department Form
class DepartmentForm(forms.ModelForm):
    """Form for creating and updating departments."""
    
    class Meta:
        model = Department
        fields = ['name', 'code', 'description', 'parent']
        widgets = {
            'name': forms.TextInput(attrs={'class': 'form-control'}),
            'code': forms.TextInput(attrs={'class': 'form-control'}),
            'description': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
            'parent': forms.Select(attrs={'class': 'form-select'}),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        # Exclude self from parent choices to prevent circular references
        if self.instance and self.instance.pk:
            self.fields['parent'].queryset = Department.objects.exclude(pk=self.instance.pk)

    def clean_code(self):
        code = self.cleaned_data.get('code')
        if code:
            # Check if code exists for other departments
            dept_qs = Department.objects.filter(code=code)
            if self.instance and self.instance.pk:
                dept_qs = dept_qs.exclude(pk=self.instance.pk)
            if dept_qs.exists():
                raise ValidationError(_('Department code already exists.'))
        return code

# Position Form
class PositionForm(forms.ModelForm):
    """Form for creating and updating positions."""
    
    class Meta:
        model = Position
        fields = ['name', 'code', 'department', 'description', 'level']
        widgets = {
            'name': forms.TextInput(attrs={'class': 'form-control'}),
            'code': forms.TextInput(attrs={'class': 'form-control'}),
            'department': forms.Select(attrs={'class': 'form-select'}),
            'description': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
            'level': forms.NumberInput(attrs={'class': 'form-control'}),
        }

    def clean_code(self):
        code = self.cleaned_data.get('code')
        if code:
            # Check if code exists for other positions
            pos_qs = Position.objects.filter(code=code)
            if self.instance and self.instance.pk:
                pos_qs = pos_qs.exclude(pk=self.instance.pk)
            if pos_qs.exists():
                raise ValidationError(_('Position code already exists.'))
        return code

 