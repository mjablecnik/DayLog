import '../../data/energy_models.dart';

/// How an entry form was closed, so the caller can show the right snackbar.
sealed class SheetOutcome {
  const SheetOutcome();

  const factory SheetOutcome.saved() = SavedOutcome;
  const factory SheetOutcome.deleted(DeletedEntry snapshot) = DeletedOutcome;
}

final class SavedOutcome extends SheetOutcome {
  const SavedOutcome();
}

final class DeletedOutcome extends SheetOutcome {
  const DeletedOutcome(this.snapshot);

  final DeletedEntry snapshot;
}
