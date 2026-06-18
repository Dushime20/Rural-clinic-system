import { Router } from 'express';
import authRoutes from './auth.routes';
import userRoutes from './user.routes';
import patientRoutes from './patient.routes';
import diagnosisRoutes from './diagnosis.routes';
import syncRoutes from './sync.routes';
import analyticsRoutes from './analytics.routes';
import appointmentRoutes from './appointment.routes';
import labRoutes from './lab.routes';
import prescriptionRoutes from './prescription.routes';
import medicationRoutes from './medication.routes';
import pharmacyRoutes from './pharmacy.routes';
import pharmacyManagerRoutes from './pharmacy-manager.routes';
import fhirRoutes from './fhir.routes';
import notificationRoutes from './notification.routes';
import auditRoutes from './audit.routes';
import reportRoutes from './report.routes';
import adminClinicRoutes from './admin-clinic.routes';
import clinicManagerRoutes from './clinic-manager.routes';
import clinicsRoutes from './clinics.routes';
import diseaseMappingsRoutes from './disease-mappings.routes';
import adminDiseaseMappingRoutes from './admin-disease-mapping.routes';

const router = Router();

// Mount routes
router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/patients', patientRoutes);
router.use('/diagnosis', diagnosisRoutes);
router.use('/sync', syncRoutes);
router.use('/analytics', analyticsRoutes);
router.use('/appointments', appointmentRoutes);
router.use('/lab', labRoutes);
router.use('/prescriptions', prescriptionRoutes);
router.use('/medications', medicationRoutes);
router.use('/pharmacy', pharmacyRoutes);
router.use('/pharmacy-manager', pharmacyManagerRoutes);
router.use('/fhir', fhirRoutes);
router.use('/notifications', notificationRoutes);
router.use('/audit', auditRoutes);
router.use('/reports', reportRoutes);
router.use('/admin/clinics', adminClinicRoutes);
router.use('/admin/disease-mappings', adminDiseaseMappingRoutes);
router.use('/clinic-manager', clinicManagerRoutes);
router.use('/clinics', clinicsRoutes);
router.use('/disease-mappings', diseaseMappingsRoutes);

export default router;
