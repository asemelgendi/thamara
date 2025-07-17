class _Interval {
  int start;
  int end;
  _Interval(this.start, this.end);
}

extension _IntervalMerge on List<_Interval> {
  List<_Interval> mergeOverlapping() {
    if (isEmpty) return this;
    sort((a, b) => a.start.compareTo(b.start));
    final merged = <_Interval>[];
    for (final interval in this) {
      if (merged.isEmpty) {
        merged.add(interval);
      } else {
        final last = merged.last;
        if (interval.start <= last.end + 1) {
          // Overlapping intervals: merge them.
          last.end = interval.end > last.end ? interval.end : last.end;
        } else {
          merged.add(interval);
        }
      }
    }
    return merged;
  }
}
