import { Pipe, PipeTransform } from '@angular/core';
import { StringUtil } from '@utils/string.util';

@Pipe({
  name: 'initials',
  standalone: true,
})
export class InitialsPipe implements PipeTransform {
  transform(firstName: string | null | undefined, lastName: string | null | undefined): string {
    return StringUtil.getInitials(firstName || '', lastName || '');
  }
}
