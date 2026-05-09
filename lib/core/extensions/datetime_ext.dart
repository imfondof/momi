extension DateTimeExt on DateTime {
  String toRelativeString() {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes}分钟前';
    if (diff.inDays < 1) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    if (year == now.year) return '$month月$day日';
    return '$year年$month月$day日';
  }

  String toChatTimestamp() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
