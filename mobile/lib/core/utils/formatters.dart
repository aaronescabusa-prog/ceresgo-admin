import 'dart:math' as math;

const List<String> _monthsShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdaysShort = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = twoDigits(local.minute);
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

String formatDate(DateTime value) {
  final local = value.toLocal();
  return '${_monthsShort[local.month - 1]} ${local.day}, ${local.year}';
}

String formatDateTime(DateTime value) {
  return '${formatDate(value)} · ${formatTime(value)}';
}

String formatShortDateTime(DateTime value) {
  final local = value.toLocal();
  return '${_monthsShort[local.month - 1]} ${local.day} · ${formatTime(local)}';
}

String formatIsoDate(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)}';
}

String formatRelative(DateTime value, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final difference = reference.difference(value);
  if (difference.isNegative) {
    final ahead = value.difference(reference);
    if (ahead.inMinutes < 1) {
      return 'Just now';
    }
    if (ahead.inMinutes < 60) {
      return 'In ${ahead.inMinutes} min';
    }
    if (ahead.inHours < 24) {
      return 'In ${ahead.inHours} hr';
    }
    return formatShortDateTime(value);
  }
  if (difference.inMinutes < 1) {
    return 'Just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} hr ago';
  }
  if (difference.inDays == 1) {
    return 'Yesterday';
  }
  if (difference.inDays < 7) {
    return '${difference.inDays} days ago';
  }
  return formatDate(value);
}

String formatPeso(num amount) {
  final fixed = amount.toDouble().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();
  for (var index = 0; index < whole.length; index++) {
    final remaining = whole.length - index;
    buffer.write(whole[index]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }
  return '₱$buffer.${parts.last}';
}

String formatDurationMinutes(int? minutes) {
  if (minutes == null || minutes <= 0) {
    return 'Not available';
  }
  final hours = minutes ~/ 60;
  final remainder = minutes % 60;
  if (hours == 0) {
    return '$remainder min';
  }
  if (remainder == 0) {
    return '$hours hr';
  }
  return '$hours hr $remainder min';
}

String initialsOf(String value) {
  final parts = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) {
    return '?';
  }
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
      .toUpperCase();
}

String greetingFor(DateTime value) {
  final hour = value.hour;
  if (hour < 12) {
    return 'Good morning';
  }
  if (hour < 18) {
    return 'Good afternoon';
  }
  return 'Good evening';
}

String weekdayShort(DateTime value) => _weekdaysShort[value.weekday - 1];

String titleCase(String value) {
  return value
      .split(RegExp(r'[_\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

String friendlyCategory(String code) {
  switch (code.toLowerCase()) {
    case 'regular':
      return 'Regular';
    case 'student':
      return 'Student';
    case 'senior_citizen':
    case 'senior':
      return 'Senior citizen';
    case 'pwd':
      return 'PWD';
    default:
      return titleCase(code);
  }
}

String friendlySeatAvailability(String? code) {
  switch ((code ?? '').toLowerCase()) {
    case 'available':
      return 'Seats available';
    case 'limited':
      return 'Limited seats';
    case 'full':
      return 'Full';
    default:
      return 'Not reported';
  }
}

String pluralize(int count, String singular, [String? plural]) {
  if (count == 1) {
    return '$count $singular';
  }
  return '$count ${plural ?? '${singular}s'}';
}

int ageInMinutes(DateTime value, {DateTime? now}) {
  return math.max(0, (now ?? DateTime.now()).difference(value).inMinutes);
}

String parseOperatingDays(List<String> days) {
  if (days.isEmpty) {
    return 'Days not published';
  }
  if (days.length == 7) {
    return 'Daily';
  }
  const weekdayOrder = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  final sorted = days
      .map((day) => day.length >= 3 ? day.substring(0, 3) : day)
      .where(weekdayOrder.contains)
      .toSet()
      .toList()
    ..sort((a, b) => weekdayOrder.indexOf(a).compareTo(weekdayOrder.indexOf(b)));
  return sorted.isEmpty ? days.join(', ') : sorted.join(', ');
}
