/// Thrown by `CampaignPortabilityService.importCampaign` when the file
/// isn't a `.dhcampaign` export this app version understands.
class InvalidCampaignFileException implements Exception {
  const InvalidCampaignFileException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thrown when the file being imported was exported by a newer app version
/// than this one understands (`manifest.formatVersion` is ahead of what
/// this build can read).
class UnsupportedCampaignFormatException implements Exception {
  const UnsupportedCampaignFormatException();
}

/// Thrown when a campaign with the same id already exists on this install.
/// IDs are preserved verbatim on import (see ARCHITECTURE.md — remapping
/// every foreign key across a dozen tables wasn't worth it given UUID
/// collisions between independent installs are practically impossible), so
/// re-importing the same export twice is the one case this can trigger.
class CampaignAlreadyExistsException implements Exception {
  const CampaignAlreadyExistsException(this.campaignName);
  final String campaignName;
}
