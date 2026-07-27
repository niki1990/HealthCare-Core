import { Pipe, PipeTransform } from '@angular/core';
import { StringUtil } from '@utils/string.util';

@Pipe({
  name: 'fullName',
  standalone: true,
})
export class FullNamePipe implements PipeTransform {
  transform(
    firstName: string | null | undefined,
    middleName?: string | null,
    lastName?: string | null,
  ): string {
    return StringUtil.getFullName(firstName || '', middleName, lastName || '');
  }
}
