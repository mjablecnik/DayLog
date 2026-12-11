/// Why a sleep cannot be saved.
enum SleepError { startNotBeforeWake }

/// The time from [sleepStart] to [wakeTime], or null when the start is unknown.
Duration? sleepLength(DateTime? sleepStart, DateTime wakeTime) =>
    sleepStart == null ? null : wakeTime.difference(sleepStart);

/// The error of a sleep, or null when the start is unknown or before the wake time.
SleepError? validateSleep(DateTime? sleepStart, DateTime wakeTime) {
  if (sleepStart != null && !sleepStart.isBefore(wakeTime)) {
    return SleepError.startNotBeforeWake;
  }
  return null;
}
