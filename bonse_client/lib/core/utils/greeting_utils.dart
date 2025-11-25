class GreetingUtils {
  /// Returns a time-based greeting based on the current hour
  static String getTimeBasedGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  /// Returns a personalized greeting with the user's name
  static String getPersonalizedGreeting(String? firstName) {
    final greeting = getTimeBasedGreeting();

    if (firstName != null && firstName.isNotEmpty) {
      return '$greeting, $firstName!';
    }

    return '$greeting!';
  }

  /// Returns a welcome back message
  static String getWelcomeBackMessage(String? firstName) {
    if (firstName != null && firstName.isNotEmpty) {
      return 'Welcome back, $firstName!';
    }

    return 'Welcome back!';
  }

  /// Returns a formatted countdown string for appointments
  static String getCountdownText(DateTime appointmentTime) {
    final now = DateTime.now();
    final difference = appointmentTime.difference(now);

    if (difference.isNegative) {
      return 'Started';
    }

    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;

    if (days > 0) {
      if (days == 1) {
        return 'Starts in 1 day';
      }
      return 'Starts in $days days';
    }

    if (hours > 0) {
      if (hours == 1) {
        return minutes > 0
            ? 'Starts in 1 hour $minutes min'
            : 'Starts in 1 hour';
      }
      return 'Starts in $hours hours';
    }

    if (minutes > 0) {
      if (minutes == 1) {
        return 'Starts in 1 minute';
      }
      return 'Starts in $minutes minutes';
    }

    return 'Starting now';
  }

  /// Returns status badge text for appointments
  static String getStatusBadgeText(DateTime appointmentTime) {
    final now = DateTime.now();
    final difference = appointmentTime.difference(now);

    // Check if appointment is today
    if (appointmentTime.year == now.year &&
        appointmentTime.month == now.month &&
        appointmentTime.day == now.day) {
      // Within 30 minutes
      if (difference.inMinutes <= 30 && difference.inMinutes >= 0) {
        return 'Check-in Available';
      }
      return 'Today';
    }

    // Check if appointment is tomorrow
    final tomorrow = now.add(const Duration(days: 1));
    if (appointmentTime.year == tomorrow.year &&
        appointmentTime.month == tomorrow.month &&
        appointmentTime.day == tomorrow.day) {
      return 'Tomorrow';
    }

    // Check if within this week
    if (difference.inDays <= 7 && difference.inDays > 0) {
      return 'This Week';
    }

    return 'Upcoming';
  }

  /// Determines if the "Join Waiting Room" button should be shown
  static bool shouldShowJoinButton(DateTime appointmentTime) {
    final now = DateTime.now();
    final difference = appointmentTime.difference(now);

    // Show button 30 minutes before until appointment start
    return difference.inMinutes <= 30 && difference.inMinutes >= -5;
  }

  /// Returns formatted date for display
  static String getFormattedDate(DateTime date) {
    final now = DateTime.now();

    // Today
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }

    // Tomorrow
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow';
    }

    // Yesterday
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }

    // Within this week - show day name
    if (date.difference(now).inDays.abs() < 7) {
      return _getDayName(date.weekday);
    }

    // Otherwise show full date
    return '${_getMonthName(date.month)} ${date.day}, ${date.year}';
  }

  /// Returns formatted time for display
  static String getFormattedTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');

    return '$displayHour:$displayMinute $period';
  }

  /// Returns formatted date and time
  static String getFormattedDateTime(DateTime dateTime) {
    return '${getFormattedDate(dateTime)} at ${getFormattedTime(dateTime)}';
  }

  static String _getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return '';
    }
  }

  static String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'Jan';
      case 2:
        return 'Feb';
      case 3:
        return 'Mar';
      case 4:
        return 'Apr';
      case 5:
        return 'May';
      case 6:
        return 'Jun';
      case 7:
        return 'Jul';
      case 8:
        return 'Aug';
      case 9:
        return 'Sep';
      case 10:
        return 'Oct';
      case 11:
        return 'Nov';
      case 12:
        return 'Dec';
      default:
        return '';
    }
  }
}
