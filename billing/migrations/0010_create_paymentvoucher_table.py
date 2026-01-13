# Generated manually to fix PaymentVoucher table creation

from django.db import migrations, models
import django.db.models.deletion
import django.utils.timezone


class Migration(migrations.Migration):

    dependencies = [
        ("billing", "0009_auto_20250806_2152"),
    ]

    operations = [
        migrations.RunSQL(
            # Create the PaymentVoucher table if it doesn't exist
            """
            CREATE TABLE IF NOT EXISTS billing_paymentvoucher (
                id SERIAL PRIMARY KEY,
                voucher_number VARCHAR(50) UNIQUE NOT NULL,
                invoice_id INTEGER REFERENCES billing_invoice(id) ON DELETE SET NULL,
                date DATE NOT NULL DEFAULT CURRENT_DATE,
                payee VARCHAR(200) NOT NULL,
                payee_contact VARCHAR(100) NOT NULL DEFAULT '',
                expense_category VARCHAR(30) NOT NULL DEFAULT 'other',
                payment_method VARCHAR(20) NOT NULL DEFAULT 'bank_transfer',
                amount_in_words VARCHAR(300) NOT NULL DEFAULT '',
                amount_usd DECIMAL(12,2) NOT NULL DEFAULT 0,
                currency VARCHAR(3) NOT NULL DEFAULT 'USD',
                payment_purpose TEXT NOT NULL,
                supporting_documents TEXT NOT NULL DEFAULT '',
                budget_code VARCHAR(50) NOT NULL DEFAULT '',
                payment_reference VARCHAR(100) NOT NULL DEFAULT '',
                prepared_by VARCHAR(200) NOT NULL DEFAULT '',
                authorised_by VARCHAR(200) NOT NULL DEFAULT '',
                received_by VARCHAR(200) NOT NULL DEFAULT '',
                received_date DATE NULL,
                notes TEXT NOT NULL DEFAULT '',
                created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
                updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
                created_by_id INTEGER REFERENCES auth_user(id) ON DELETE SET NULL
            );
            
            -- Create index on voucher_number for fast lookups
            CREATE INDEX IF NOT EXISTS billing_paymentvoucher_voucher_number_idx ON billing_paymentvoucher(voucher_number);
            CREATE INDEX IF NOT EXISTS billing_paymentvoucher_date_idx ON billing_paymentvoucher(date);
            CREATE INDEX IF NOT EXISTS billing_paymentvoucher_invoice_id_idx ON billing_paymentvoucher(invoice_id);
            """,
            # Reverse migration - drop table
            "DROP TABLE IF EXISTS billing_paymentvoucher CASCADE;"
        )
    ]