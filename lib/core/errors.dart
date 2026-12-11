/// Base type of every error the domain layer throws on purpose.
///
/// Messages are for logs only; user-facing text is localized in the UI layer.
sealed class DomainError implements Exception {
  const DomainError();

  String get message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input rejected before any write (empty or over-long name, bad reorder list...).
final class ValidationError extends DomainError {
  const ValidationError(this.field, this.detail);

  /// The offending field, so the UI can show an inline message.
  final String field;
  final String detail;

  @override
  String get message => 'invalid $field: $detail';
}

/// The referenced Quest, Mission or rule does not exist (any more).
final class NotFoundError extends DomainError {
  const NotFoundError(this.entity, this.id);

  final String entity;
  final int id;

  @override
  String get message => '$entity $id not found';
}

/// The operation is not allowed in the current state of the data.
final class InvalidStateError extends DomainError {
  const InvalidStateError(this.reason);

  final String reason;

  @override
  String get message => reason;
}

/// A database error; the transaction was rolled back and all data is unchanged.
final class StorageError extends DomainError {
  const StorageError(this.cause);

  final Object cause;

  @override
  String get message => 'storage failure: $cause';
}

/// An Energy entry or sleep time is later than now.
final class FutureTimeError extends DomainError {
  const FutureTimeError();

  @override
  String get message => 'the time is in the future';
}

/// The sleep start is not before the wake time.
final class SleepOrderError extends DomainError {
  const SleepOrderError();

  @override
  String get message => 'the sleep start is not before the wake time';
}

/// A check or morning entry without energy or mood.
final class MissingValueError extends DomainError {
  const MissingValueError(this.field);

  final String field;

  @override
  String get message => 'missing value: $field';
}

/// A note entry without text.
final class BlankNoteError extends DomainError {
  const BlankNoteError();

  @override
  String get message => 'the note is blank';
}

/// The reminder window ends at or before its start, or the interval is not offered.
final class InvalidWindowError extends DomainError {
  const InvalidWindowError();

  @override
  String get message => 'the reminder window is invalid';
}

/// A second morning entry for one Energy_Day.
final class MorningExistsError extends DomainError {
  const MorningExistsError();

  @override
  String get message => 'the day already has a morning entry';
}
