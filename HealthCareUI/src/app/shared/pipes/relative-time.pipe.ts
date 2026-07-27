import { Pipe, PipeTransform } from '@angular/core';
import { DateUtil } from '@utils/date.util';

@Pipe({
  name: 'relativeTime',
  standalone: true,
})
export class RelativeTimePipe implements PipeTransform {
  transform(value: string | Date | null | undefined): string {
    if (!value) return '';
    return DateUtil.getRelativeTime(value);
  }
}
