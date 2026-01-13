# Add missing columns to existing PaymentVoucher table

from django.db import migrations


class Migration(migrations.Migration):

    dependencies = [
        ("billing", "0010_create_paymentvoucher_table"),
    ]

    operations = [
        migrations.RunSQL(
            # Add missing columns to existing PaymentVoucher table
            """
            -- Add payee_contact column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS payee_contact VARCHAR(100) DEFAULT '';
            
            -- Add expense_category column  
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS expense_category VARCHAR(30) DEFAULT 'other';
            
            -- Add payment_method column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS payment_method VARCHAR(20) DEFAULT 'bank_transfer';
            
            -- Add currency column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS currency VARCHAR(3) DEFAULT 'USD';
            
            -- Add supporting_documents column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS supporting_documents TEXT DEFAULT '';
            
            -- Add budget_code column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS budget_code VARCHAR(50) DEFAULT '';
            
            -- Add payment_reference column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS payment_reference VARCHAR(100) DEFAULT '';
            
            -- Add received_date column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS received_date DATE;
            
            -- Add notes column
            ALTER TABLE billing_paymentvoucher 
            ADD COLUMN IF NOT EXISTS notes TEXT DEFAULT '';
            
            -- Update existing records to have proper defaults
            UPDATE billing_paymentvoucher SET 
                payee_contact = COALESCE(payee_contact, ''),
                expense_category = COALESCE(expense_category, 'other'),
                payment_method = COALESCE(payment_method, 'bank_transfer'),
                currency = COALESCE(currency, 'USD'),
                supporting_documents = COALESCE(supporting_documents, ''),
                budget_code = COALESCE(budget_code, ''),
                payment_reference = COALESCE(payment_reference, ''),
                notes = COALESCE(notes, '');
            """,
            # Reverse migration - remove the columns
            """
            ALTER TABLE billing_paymentvoucher 
            DROP COLUMN IF EXISTS payee_contact,
            DROP COLUMN IF EXISTS expense_category,
            DROP COLUMN IF EXISTS payment_method,
            DROP COLUMN IF EXISTS currency,
            DROP COLUMN IF EXISTS supporting_documents,
            DROP COLUMN IF EXISTS budget_code,
            DROP COLUMN IF EXISTS payment_reference,
            DROP COLUMN IF EXISTS received_date,
            DROP COLUMN IF EXISTS notes;
            """
        )
    ]