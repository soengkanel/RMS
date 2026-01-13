from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):

    dependencies = [
        ('zone', '0023_fix_cascade_delete_constraints'),
    ]

    operations = [
        # Re-create WorkerChangeHistory foreign key with explicit CASCADE
        migrations.AlterField(
            model_name='workerchangehistory',
            name='worker',
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.CASCADE,
                related_name='change_history',
                to='zone.worker'
            ),
        ),
        
        # Re-create Document foreign key with explicit CASCADE  
        migrations.AlterField(
            model_name='document',
            name='worker',
            field=models.ForeignKey(
                blank=True,
                null=True,
                on_delete=django.db.models.deletion.CASCADE,
                related_name='documents',
                to='zone.worker'
            ),
        ),
        
        # Re-create WorkerAssignment foreign key with explicit CASCADE
        migrations.AlterField(
            model_name='workerassignment',
            name='worker',
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.CASCADE,
                related_name='assignments',
                to='zone.worker'
            ),
        ),
        
        # Re-create WorkerProbationPeriod foreign key with explicit CASCADE
        migrations.AlterField(
            model_name='workerprobationperiod',
            name='worker',
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.CASCADE,
                related_name='probation_periods',
                to='zone.worker',
                verbose_name='Worker'
            ),
        ),
    ]