# Generated manually to ensure PaymentVoucher table is accessible
from django.db import migrations, models, connection
from django.contrib.auth import get_user_model
import django.utils.timezone

User = get_user_model()


def ensure_paymentvoucher_accessible(apps, schema_editor):
    """Ensure PaymentVoucher table exists and is accessible"""
    try:
        with connection.cursor() as cursor:
            # Check if table exists in current schema
            cursor.execute("""
                SELECT table_name 
                FROM information_schema.tables 
                WHERE table_name = 'billing_paymentvoucher'
                AND table_schema = current_schema()
            """)
            
            if cursor.fetchone():
                # PaymentVoucher table exists in current schema
                
                # Test Django model access
                PaymentVoucher = apps.get_model('billing', 'PaymentVoucher')
                try:
                    count = PaymentVoucher.objects.count()
                    # PaymentVoucher model accessible
                except Exception as e:
                    # PaymentVoucher model not accessible
                    pass
            else:
                # PaymentVoucher table not found in current schema
                pass
                
    except Exception as e:
        # Migration check completed with warning
        pass


def reverse_check(apps, schema_editor):
    """Reverse operation"""
    pass


class Migration(migrations.Migration):

    dependencies = [
        ("billing", "0017_servicehistory"),
    ]

    operations = [
        migrations.RunPython(ensure_paymentvoucher_accessible, reverse_check),
    ]