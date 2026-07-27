import { Pipe, PipeTransform } from '@angular/core';
import { StringUtil } from '@utils/string.util';

@Pipe({
  name: 'truncate',
  standalone: true,
})
export class TruncatePipe implements PipeTransform {
  transform(value: string | null | undefined, maxLength = 50): string {
    if (!value) return '';
    return StringUtil.truncate(value, maxLength);
  }
}
