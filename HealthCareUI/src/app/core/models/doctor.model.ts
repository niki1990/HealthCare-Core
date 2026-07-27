export interface DoctorDto {
  doctorId: string;
  userId: string;
  doctorNumber: string;
  firstName: string;
  middleName?: string;
  lastName: string;
  title?: string;
  suffix?: string;
  departmentId: string;
  departmentName?: string;
  primarySpecialtyId: string;
  primarySpecialtyName?: string;
  licenseNumber: string;
  licenseState?: string;
  licenseExpiryDate: string;
  npiNumber?: string;
  deaNumber?: string;
  dateOfBirth?: string;
  genderCode?: string;
  primaryPhone: string;
  secondaryPhone?: string;
  email: string;
  biography?: string;
  profilePhotoUrl?: string;
  yearsOfExperience?: number;
  consultationFee: number;
  followUpFee: number;
  isActive: boolean;
  isAcceptingPatients: boolean;
  joinDate: string;
  createdDate: string;
}

export interface DoctorListDto {
  doctorId: string;
  doctorNumber: string;
  firstName: string;
  lastName: string;
  title?: string;
  departmentName?: string;
  primarySpecialtyName?: string;
  email: string;
  primaryPhone: string;
  consultationFee: number;
  isActive: boolean;
  isAcceptingPatients: boolean;
}

export interface CreateDoctorRequest {
  userId: string;
  doctorNumber: string;
  firstName: string;
  middleName?: string;
  lastName: string;
  title?: string;
  suffix?: string;
  departmentId: string;
  primarySpecialtyId: string;
  licenseNumber: string;
  licenseState?: string;
  licenseExpiryDate: string;
  npiNumber?: string;
  deaNumber?: string;
  dateOfBirth?: string;
  genderCode?: string;
  primaryPhone: string;
  secondaryPhone?: string;
  email: string;
  biography?: string;
  profilePhotoUrl?: string;
  yearsOfExperience?: number;
  consultationFee: number;
  followUpFee: number;
  isAcceptingPatients: boolean;
  joinDate: string;
}
