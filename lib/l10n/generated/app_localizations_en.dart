// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageName => 'English';

  @override
  String get commonDefaultRemoteName => 'Remote';

  @override
  String get commonDone => 'Done';

  @override
  String get commonDismiss => 'Dismiss';

  @override
  String commonDeleteLabel(String name) {
    return 'Delete $name';
  }

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonNewRemote => 'New remote';

  @override
  String get commonRemoteNotFound => 'Remote not found';

  @override
  String get homeTitle => 'Remotes';

  @override
  String get homeLoadFailed => 'Couldn\'t load remotes';

  @override
  String get homeDeleteHint => 'Tap × to delete a remote';

  @override
  String homeButtonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buttons',
      one: '1 button',
    );
    return '$_temp0';
  }

  @override
  String homeTileLabel(String name, String count) {
    return '$name, $count';
  }

  @override
  String get remoteBack => 'Back to remotes';

  @override
  String get remoteEdit => 'Edit remote';

  @override
  String get remoteCaptureButtons => 'Capture buttons';

  @override
  String get remoteNoBlaster =>
      'This phone has no IR blaster, so sending is unavailable.';

  @override
  String get remoteUnmappedHint => 'Outlined buttons are still unmapped';

  @override
  String get remoteNoReceiver => 'No IR receiver connected.';

  @override
  String get remoteNoSignalHint =>
      'Buttons do nothing until they have a signal';

  @override
  String get remotePlugInReceiver => 'Plug in the receiver to capture buttons';

  @override
  String get newRemotePhotographTitle => 'Photograph your remote';

  @override
  String get newRemotePhotographHint =>
      'Lay it flat with the buttons facing up, in good light.';

  @override
  String get newRemoteTakePhoto => 'Take photo';

  @override
  String get newRemoteChooseGallery => 'Choose from gallery';

  @override
  String get newRemoteCameraFailed => 'Couldn\'t open the camera.';

  @override
  String get newRemoteGalleryFailed => 'Couldn\'t open the gallery.';

  @override
  String get generatingReadFailed => 'Couldn\'t read this remote';

  @override
  String get generatingFindingButtons => 'Finding buttons…';

  @override
  String get editorTitle => 'Edit remote';

  @override
  String get editorBlankRemote => 'Start with a blank remote';

  @override
  String get editorRefineTitle => 'Refine with AI';

  @override
  String get editorRefineNoteHint => 'What should change? (optional)';

  @override
  String get editorRefineHelper => 'Leave empty to re-check against the photo.';

  @override
  String get editorRefineAction => 'Refine';

  @override
  String get editorRefineFailed => 'Couldn\'t refine this remote';

  @override
  String get editorHintDelete => 'Tap × to delete a component';

  @override
  String get editorHintDrag => 'Drag to add or move · tap a button to edit';

  @override
  String get editorNameLabel => 'Name';

  @override
  String get editorPaletteButton => 'Button';

  @override
  String get editorPaletteWide => 'Wide';

  @override
  String get editorPaletteNumbers => 'Numbers';

  @override
  String get editorPaletteDpad => 'D-pad';

  @override
  String get editorPaletteVolume => 'Volume';

  @override
  String get editorPaletteChannel => 'Channel';

  @override
  String get editorPaletteMediaRow => 'Playback';

  @override
  String get editorPaletteTransportRow => 'Media';

  @override
  String get editorPaletteNav => 'Nav';

  @override
  String get editorPaletteColours => 'Colours';

  @override
  String get editorPaletteSettings => 'Settings';

  @override
  String get buttonSheetTitle => 'Edit button';

  @override
  String get buttonSheetLabel => 'Label';

  @override
  String get buttonSheetText => 'Text';

  @override
  String get buttonSheetTextHint => 'Custom text';

  @override
  String get buttonSheetColour => 'Colour';

  @override
  String get buttonSheetGroupCommon => 'COMMON';

  @override
  String get buttonSheetGroupNavigation => 'NAVIGATION';

  @override
  String get buttonSheetGroupTv => 'TV';

  @override
  String get buttonSheetGroupPicture => 'PICTURE';

  @override
  String get buttonSheetGroupPlayback => 'PLAYBACK';

  @override
  String get buttonSheetGroupNumbers => 'NUMBERS';

  @override
  String get buttonSheetGroupColours => 'COLOURS';

  @override
  String get buttonSheetCaptionVolume => 'VOL';

  @override
  String get buttonSheetCaptionChannel => 'CH';

  @override
  String get buttonColorDefault => 'Default';

  @override
  String get buttonColorOrange => 'Orange';

  @override
  String get buttonColorPurple => 'Purple';

  @override
  String get buttonColorWhite => 'White';

  @override
  String get captureProgress => 'Capture progress';

  @override
  String get captureTitle => 'Capture';

  @override
  String get captureStopTooltip => 'Stop capture';

  @override
  String captureConflict(int number) {
    return 'That signal is already on Button $number.';
  }

  @override
  String get capturePressHighlighted => 'Press the highlighted button';

  @override
  String get captureUndoClearTooltip => 'Undo clear';

  @override
  String get captureClearSignalTooltip => 'Clear signal';

  @override
  String get captureNext => 'Next';

  @override
  String get captureSkip => 'Skip';

  @override
  String get captureFinish => 'Finish';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceHeader => 'APPEARANCE';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeSystemTooltip => 'Follow the phone setting';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsDataHeader => 'DATA';

  @override
  String get settingsAboutHeader => 'ABOUT';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get transferExport => 'Export remotes';

  @override
  String get transferImport => 'Import remotes';

  @override
  String get transferHint =>
      'Remotes already on this phone are only replaced by a newer copy.';

  @override
  String get transferExportDone => 'Export done';

  @override
  String transferExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count remotes',
      one: 'Exported 1 remote',
    );
    return '$_temp0';
  }

  @override
  String get transferExportNothing => 'No remotes to export';

  @override
  String get transferExportFailed => 'Export failed';

  @override
  String get transferExportFailedText =>
      'Couldn\'t save the file. Try again or pick another place.';

  @override
  String get transferImportDone => 'Import done';

  @override
  String get transferImportTitle => 'Import';

  @override
  String get transferImportFailed => 'Import failed';

  @override
  String get transferImportFailedText =>
      'Couldn\'t read this file. Pick a JSON file exported from this app.';

  @override
  String transferAllPresent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count remotes are already on this phone',
      one: 'This remote is already on this phone',
    );
    return '$_temp0';
  }

  @override
  String transferImportedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count remotes',
      one: 'Imported 1 remote',
    );
    return '$_temp0';
  }

  @override
  String transferUpdatedPart(int count) {
    return 'updated $count';
  }

  @override
  String transferUpdatedFirstPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated $count remotes',
      one: 'Updated 1 remote',
    );
    return '$_temp0';
  }

  @override
  String transferUnchangedPart(int count) {
    return '$count already on this phone';
  }

  @override
  String componentSingle(String label) {
    return '$label button';
  }

  @override
  String get componentPower => 'power button';

  @override
  String get componentNumberPad => 'number pad';

  @override
  String get componentDPad => 'd-pad';

  @override
  String get componentRocker => 'rocker';

  @override
  String get componentMediaRow => 'playback row';

  @override
  String get componentTransportRow => 'media row';

  @override
  String get componentNavRow => 'nav row';

  @override
  String get componentColorRow => 'colour row';

  @override
  String get labelNone => 'Unlabelled';

  @override
  String get labelPower => 'Power';

  @override
  String get labelMute => 'Mute';

  @override
  String get labelVolUp => 'Volume up';

  @override
  String get labelVolDown => 'Volume down';

  @override
  String get labelChUp => 'Channel up';

  @override
  String get labelChDown => 'Channel down';

  @override
  String get labelUp => 'Up';

  @override
  String get labelDown => 'Down';

  @override
  String get labelLeft => 'Left';

  @override
  String get labelRight => 'Right';

  @override
  String get labelOk => 'OK';

  @override
  String get labelBack => 'Back';

  @override
  String get labelHome => 'Home';

  @override
  String get labelMenu => 'Menu';

  @override
  String get labelExit => 'Exit';

  @override
  String get labelSettings => 'Settings';

  @override
  String get labelPlay => 'Play';

  @override
  String get labelPause => 'Pause';

  @override
  String get labelPlayPause => 'Play/pause';

  @override
  String get labelStop => 'Stop';

  @override
  String get labelRewind => 'Rewind';

  @override
  String get labelFastForward => 'Fast forward';

  @override
  String get labelPrevious => 'Previous';

  @override
  String get labelNext => 'Next';

  @override
  String get labelRecord => 'Record';

  @override
  String get labelRed => 'Red';

  @override
  String get labelGreen => 'Green';

  @override
  String get labelYellow => 'Yellow';

  @override
  String get labelBlue => 'Blue';

  @override
  String get labelInput => 'Input';

  @override
  String get labelInfo => 'Info';

  @override
  String get labelGuide => 'Guide';

  @override
  String get labelChannelList => 'Channel list';

  @override
  String get labelRecall => 'Last channel';

  @override
  String get labelTeletext => 'Teletext';

  @override
  String get labelSubtitles => 'Subtitles';

  @override
  String get labelSleep => 'Sleep timer';

  @override
  String get labelFavourite => 'Favourites';

  @override
  String get labelAspect => 'Aspect ratio';

  @override
  String get labelPictureMode => 'Picture mode';

  @override
  String get labelPip => 'Picture in picture';

  @override
  String get labelTv => 'TV';

  @override
  String get labelApps => 'Apps';

  @override
  String get labelOptions => 'Options';

  @override
  String get labelSearch => 'Search';

  @override
  String get labelPageUp => 'Page up';

  @override
  String get labelPageDown => 'Page down';

  @override
  String get labelRepeat => 'Repeat';

  @override
  String get labelLive => 'Live';

  @override
  String get labelBluetooth => 'Bluetooth';

  @override
  String get labelBrighter => 'Brighter';

  @override
  String get labelDimmer => 'Dimmer';

  @override
  String get labelTimer => 'Timer';

  @override
  String labelDigit(int digit) {
    return 'Digit $digit';
  }

  @override
  String get illustrationFrame => 'A remote lying flat inside a camera frame';

  @override
  String get illustrationPhoto => 'Photo of the remote';

  @override
  String get illustrationScanning =>
      'Photo of the remote with the button groups found so far outlined';
}
