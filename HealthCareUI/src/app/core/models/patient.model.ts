export interface PatientDto {
  patientId: string;
  patientNumber: string;
  firstName: string;
  middleName?: string;
  lastName: string;
  dateOfBirth: string;
  genderName: string;
  maritalStatusName?: string;
  bloodTypeName?: string;
  primaryPhone: string;
  email?: string;
  city?: string;
  state?: string;
  country?: string;
  isActive: boolean;
  registrationDate: string;
}

export interface PatientDetailDto {
  patientId: string;
  userId: string;
  patientNumber: string;
  firstName: string;
  middleName?: string;
  lastName: string;
  dateOfBirth: string;
  genderName: string;
  maritalStatusName?: string;
  bloodTypeName?: string;
  nationalId?: string;
  nationality?: string;
  primaryPhone: string;
  secondaryPhone?: string;
  email?: string;
  addressLine1?: string;
  addressLine2?: string;
  city?: string;
  state?: string;
  postalCode?: string;
  country?: string;
  isActive: boolean;
  registrationDate: string;
  profilePhotoUrl?: string;
  emergencyContacts: EmergencyContactDto[];
  allergies: AllergyDto[];
  medications: MedicationDto[];
}

export interface EmergencyContactDto {
  emergencyContactId: string;
  firstName: string;
  lastName: string;
  relationship: string;
  primaryPhone: string;
  isPrimary: boolean;
}

export interface AllergyDto {
  patientAllergyId: string;
  allergenName: string;
  allergyTypeName: string;
  severityName: string;
  reactionDescription?: string;
  isActive: boolean;
}

export interface MedicationDto {
  patientMedicationId: string;
  medicationName: string;
  dosage: string;
  frequency: string;
  startDate: string;
  endDate?: string;
  isCurrentlyTaking: boolean;
}

export interface VitalSignDto {
  vitalSignId: string;
  recordedAt: string;
  recordedBy: string;
  heightCm?: number;
  weightKg?: number;
  bmiValue?: number;
  temperatureCelsius?: number;
  bloodPressureSystolic?: number;
  bloodPressureDiastolic?: number;
  heartRateBpm?: number;
  respiratoryRateRpm?: number;
  oxygenSaturationPct?: number;
  bloodGlucoseMgDl?: number;
}

export interface CreatePatientRequest {
  userId: string;
  firstName: string;
  middleName?: string;
  lastName: string;
  dateOfBirth: string;
  genderId: string;
  maritalStatusId?: string;
  bloodTypeId?: string;
  nationalId?: string;
  nationality?: string;
  primaryPhone: string;
  secondaryPhone?: string;
  email?: string;
  addressLine1?: string;
  addressLine2?: string;
  city?: string;
  state?: string;
  postalCode?: string;
  country?: string;
}
