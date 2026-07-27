export class StringUtil {
  static capitalize(value: string): string {
    if (!value) return '';
    return value.charAt(0).toUpperCase() + value.slice(1).toLowerCase();
  }

  static titleCase(value: string): string {
    if (!value) return '';
    return value
      .split(' ')
      .map((word) => StringUtil.capitalize(word))
      .join(' ');
  }

  static truncate(value: string, maxLength: number, suffix = '...'): string {
    if (!value || value.length <= maxLength) return value;
    return value.substring(0, maxLength - suffix.length) + suffix;
  }

  static slugify(value: string): string {
    return value
      .toLowerCase()
      .trim()
      .replace(/[^\w\s-]/g, '')
      .replace(/[\s_-]+/g, '-')
      .replace(/^-+|-+$/g, '');
  }

  static getInitials(firstName: string, lastName: string): string {
    const first = firstName?.charAt(0) || '';
    const last = lastName?.charAt(0) || '';
    return `${first}${last}`.toUpperCase();
  }

  static getFullName(firstName: string, middleName: string | undefined | null, lastName: string): string {
    const parts = [firstName, middleName, lastName].filter(Boolean);
    return parts.join(' ');
  }

  static maskEmail(email: string): string {
    if (!email) return '';
    const [username, domain] = email.split('@');
    if (!username || !domain) return email;
    const masked = username.charAt(0) + '***' + username.charAt(username.length - 1);
    return `${masked}@${domain}`;
  }

  static maskPhone(phone: string): string {
    if (!phone || phone.length < 4) return phone;
    return '***' + phone.slice(-4);
  }

  static formatCurrency(amount: number, currency = 'USD', locale = 'en-US'): string {
    return new Intl.NumberFormat(locale, {
      style: 'currency',
      currency,
    }).format(amount);
  }

  static isNullOrEmpty(value: string | null | undefined): boolean {
    return value === null || value === undefined || value.trim().length === 0;
  }
}
