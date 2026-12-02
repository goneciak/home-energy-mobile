/// What is wrong with the name typed into the room form.
enum RoomNameProblem { empty, tooLong }

/// What is wrong with the description typed into the room form.
enum RoomDescriptionProblem { tooLong }

/// Client-side checks of the room form, the same limits GI Core enforces
/// (name trimmed, 1-120 characters; description trimmed, at most 500), so
/// most mistakes are caught before anything is sent. Lengths count UTF-16
/// code units, like the server does.
abstract final class RoomForm {
  static const nameMaxLength = 120;
  static const descriptionMaxLength = 500;

  /// Names offered as one-tap suggestions when a room is created (the same
  /// set the web panel offers); the localized label is the name itself.
  static const presetCount = 6;

  static RoomNameProblem? checkName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return RoomNameProblem.empty;
    if (name.length > nameMaxLength) return RoomNameProblem.tooLong;
    return null;
  }

  static RoomDescriptionProblem? checkDescription(String raw) =>
      raw.trim().length > descriptionMaxLength
      ? RoomDescriptionProblem.tooLong
      : null;
}
