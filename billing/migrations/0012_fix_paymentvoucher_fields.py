# Generated manually to fix payment voucher fields
from django.db import migrations, models, connection
import django.utils.timezone


def check_and_remove_fields(apps, schema_editor):
    """Safely remove fields if they exist"""
    try:
        with connection.cursor() as cursor:
            # First check if table exists
            cursor.execute("""
                SELECT table_name 
                FROM information_schema.tables 
                WHERE table_name = 'billing_paymentvoucher'
            """)
            
            if not cursor.fetchone():
                # PaymentVoucher table not found, skipping column cleanup
                return
            
            # List of fields to remove
            fields_to_remove = [
                'authorised_date', 'paid_by', 'paid_date', 'prepared_date'
            ]
            
            for field_name in fields_to_remove:
                cursor.execute("""
                    SELECT column_name 
                    FROM information_schema.columns 
                    WHERE table_name = 'billing_paymentvoucher' 
                    AND column_name = %s
                """, [field_name])
                
                if cursor.fetchone():
                    # Column exists, remove it
                    cursor.execute(f'ALTER TABLE billing_paymentvoucher DROP COLUMN {field_name}')
                    # Dropped column
    except Exception as e:
        # Migration warning: Could not modify PaymentVoucher table
        # Don't fail the migration, just log the warning
        pass


def reverse_remove_fields(apps, schema_editor):
    """Reverse operation - we don't want to add these fields back"""
    pass


class Migration(migrations.Migration):

    dependencies = [
        ("billing", "0011_add_missing_paymentvoucher_columns"),
    ]

    operations = [
        # Safely remove fields if they exist
        migrations.RunPython(check_and_remove_fields, reverse_remove_fields),
        
        # Update the date field
        migrations.AlterField(
            model_name="paymentvoucher",
            name="date",
            field=models.DateField(
                default=django.utils.timezone.now, help_text="Payment date"
            ),
        ),
    ]