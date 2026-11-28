from django.core.management.base import BaseCommand
from django.utils import timezone
from datetime import date, time, timedelta
from psycopg2.extras import DateTimeTZRange

from apps.accounts.models import User
from apps.clinics.models import Clinic
from apps.doctors.models import Doctor, DoctorClinic, DoctorSchedule
from apps.patients.models import Patient
from apps.appointments.models import Appointment


class Command(BaseCommand):
    help = "Seeds demo data for Mediclinic (Clinics, Doctors, Patients, Schedules, Appointments)"

    def handle(self, *args, **options):
        self.stdout.write("Seeding Mediclinic demo data...")

        # 1. Clinic
        clinic, _ = Clinic.objects.get_or_create(
            name="Mediclinic Health Center",
            defaults={
                "address": "123 Medical Enclave, Health City, Mumbai",
                "subscription_plan": Clinic.SubscriptionChoices.PRO,
                "subscription_status": "active",
                "is_active": True,
            }
        )
        self.stdout.write(f"Clinic: {clinic.name}")

        # 2. Super Admin
        super_admin, _ = User.objects.get_or_create(
            email="admin@mediclinic.com",
            defaults={
                "role": User.RoleChoices.SUPER_ADMIN,
                "first_name": "System",
                "last_name": "Admin",
                "is_staff": True,
                "is_superuser": True,
                "clinic": clinic,
            }
        )
        super_admin.set_password("Admin@123")
        super_admin.clinic = clinic
        super_admin.is_staff = True
        super_admin.is_superuser = True
        super_admin.role = User.RoleChoices.SUPER_ADMIN
        super_admin.save()

        # 3. Clinic Admin
        clinic_admin, _ = User.objects.get_or_create(
            email="clinicadmin@mediclinic.com",
            defaults={
                "role": User.RoleChoices.CLINIC_ADMIN,
                "first_name": "Clinic",
                "last_name": "Manager",
                "clinic": clinic,
            }
        )
        clinic_admin.set_password("Admin@123")
        clinic_admin.clinic = clinic
        clinic_admin.save()

        # 4. Doctor 1 (Cardiology)
        doc1_user, _ = User.objects.get_or_create(
            email="doctor@mediclinic.com",
            defaults={
                "role": User.RoleChoices.DOCTOR,
                "first_name": "Priya",
                "last_name": "Sharma",
                "clinic": clinic,
            }
        )
        doc1_user.set_password("Doctor@123")
        doc1_user.clinic = clinic
        doc1_user.save()

        doc1_profile, _ = Doctor.objects.get_or_create(
            user=doc1_user,
            defaults={
                "specialization": "Cardiology",
                "experience_years": 12,
                "qualifications": "MBBS, MD (Cardiology), DM",
                "about": "Senior Interventional Cardiologist specializing in preventive heart health and arrhythmias.",
                "languages_spoken": ["English", "Hindi"],
                "is_verified": True,
            }
        )
        doc1_clinic, _ = DoctorClinic.objects.get_or_create(
            doctor=doc1_profile,
            clinic=clinic,
            defaults={"consultation_fee": 600, "is_active": True}
        )

        # 5. Doctor 2 (Neurology)
        doc2_user, _ = User.objects.get_or_create(
            email="neurologist@mediclinic.com",
            defaults={
                "role": User.RoleChoices.DOCTOR,
                "first_name": "Rahul",
                "last_name": "Verma",
                "clinic": clinic,
            }
        )
        doc2_user.set_password("Doctor@123")
        doc2_user.clinic = clinic
        doc2_user.save()

        doc2_profile, _ = Doctor.objects.get_or_create(
            user=doc2_user,
            defaults={
                "specialization": "Neurology",
                "experience_years": 9,
                "qualifications": "MBBS, MD, DM (Neurology)",
                "about": "Consultant Neurologist specializing in neuro-rehabilitation and headache disorders.",
                "languages_spoken": ["English", "Hindi"],
                "is_verified": True,
            }
        )
        doc2_clinic, _ = DoctorClinic.objects.get_or_create(
            doctor=doc2_profile,
            clinic=clinic,
            defaults={"consultation_fee": 750, "is_active": True}
        )

        # 6. Schedules for both doctors (Mon - Sat, 09:00 - 17:00, 30 min)
        for dc in [doc1_clinic, doc2_clinic]:
            for day in range(6):  # Mon-Sat
                DoctorSchedule.objects.get_or_create(
                    doctor_clinic=dc,
                    day_of_week=day,
                    defaults={
                        "start_time": time(9, 0),
                        "end_time": time(17, 0),
                        "slot_duration": 30,
                    }
                )

        # 7. Receptionist
        receptionist, _ = User.objects.get_or_create(
            email="receptionist@mediclinic.com",
            defaults={
                "role": User.RoleChoices.RECEPTIONIST,
                "first_name": "Aarti",
                "last_name": "Patel",
                "clinic": clinic,
            }
        )
        receptionist.set_password("Receptionist@123")
        receptionist.clinic = clinic
        receptionist.save()

        # 8. Patient
        patient_user, _ = User.objects.get_or_create(
            email="patient@mediclinic.com",
            defaults={
                "role": User.RoleChoices.PATIENT,
                "first_name": "Amit",
                "last_name": "Kumar",
                "clinic": clinic,
            }
        )
        patient_user.set_password("Patient@123")
        patient_user.clinic = clinic
        patient_user.save()

        patient_profile, _ = Patient.objects.get_or_create(
            user=patient_user,
            defaults={
                "phone": "+919876543210",
                "blood_group": "B+",
                "allergies": "Penicillin",
                "date_of_birth": date(1995, 8, 15),
                "profile_completed": True,
            }
        )

        # 9. Sample Appointments for Today
        today = date.today()
        # Appointment 1: 10:00 - 10:30
        start_dt = timezone.make_aware(timezone.datetime.combine(today, time(10, 0)))
        end_dt = timezone.make_aware(timezone.datetime.combine(today, time(10, 30)))
        Appointment.objects.get_or_create(
            clinic=clinic,
            doctor_clinic=doc1_clinic,
            patient=patient_profile,
            appointment_date=today,
            start_time=time(10, 0),
            defaults={
                "end_time": time(10, 30),
                "time_range": DateTimeTZRange(start_dt, end_dt, "[]"),
                "status": Appointment.StatusChoices.WAITING,
                "reason": "Routine Cardiology Consultation",
                "queue_token": "C-001",
                "created_by": patient_user,
            }
        )

        # Appointment 2: 11:00 - 11:30
        start_dt2 = timezone.make_aware(timezone.datetime.combine(today, time(11, 0)))
        end_dt2 = timezone.make_aware(timezone.datetime.combine(today, time(11, 30)))
        Appointment.objects.get_or_create(
            clinic=clinic,
            doctor_clinic=doc2_clinic,
            patient=patient_profile,
            appointment_date=today,
            start_time=time(11, 0),
            defaults={
                "end_time": time(11, 30),
                "time_range": DateTimeTZRange(start_dt2, end_dt2, "[]"),
                "status": Appointment.StatusChoices.SCHEDULED,
                "reason": "Neurology checkup",
                "queue_token": "N-001",
                "created_by": patient_user,
            }
        )

        self.stdout.write(self.style.SUCCESS("Successfully seeded Mediclinic demo data!"))
