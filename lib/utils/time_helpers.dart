String formatReadingTime(int totalSeconds) {
  if (totalSeconds < 60) {
    return '$totalSeconds sec';
  } else if (totalSeconds < 3600) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    print('---------------------------------------');
    print('Time is ${minutes} Min ${seconds} Sec');
    // return seconds > 0 ? '$minutes min $seconds sec' : '$minutes min';
    return seconds > 0 ? 'min $minutes sec $seconds' : '$minutes min';
  } else {
    final hours = totalSeconds ~/ 3600;
    final remainder = totalSeconds % 3600;
    final minutes = remainder ~/ 60;
    return minutes > 0 ? 'hr $hours min $minutes' : '$hours hr';
  }
}
