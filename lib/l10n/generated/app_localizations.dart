import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// The name of this language, written in this language. Shown in the language picker.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @commonDefaultRemoteName.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get commonDefaultRemoteName;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get commonDismiss;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String commonDeleteLabel(String name);

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonNewRemote.
  ///
  /// In en, this message translates to:
  /// **'New remote'**
  String get commonNewRemote;

  /// No description provided for @commonRemoteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Remote not found'**
  String get commonRemoteNotFound;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remotes'**
  String get homeTitle;

  /// No description provided for @homeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load remotes'**
  String get homeLoadFailed;

  /// No description provided for @homeDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'Tap × to delete a remote'**
  String get homeDeleteHint;

  /// No description provided for @homeRemoteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Remote deleted'**
  String get homeRemoteDeleted;

  /// No description provided for @homeRestoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo failed'**
  String get homeRestoreFailedTitle;

  /// No description provided for @homeRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t bring the remote back.'**
  String get homeRestoreFailed;

  /// No description provided for @homeButtonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 button} other{{count} buttons}}'**
  String homeButtonCount(int count);

  /// No description provided for @homeTileLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count}'**
  String homeTileLabel(String name, String count);

  /// No description provided for @remoteBack.
  ///
  /// In en, this message translates to:
  /// **'Back to remotes'**
  String get remoteBack;

  /// No description provided for @remoteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit remote'**
  String get remoteEdit;

  /// No description provided for @remoteCaptureButtons.
  ///
  /// In en, this message translates to:
  /// **'Capture buttons'**
  String get remoteCaptureButtons;

  /// No description provided for @remoteMapFromDatabase.
  ///
  /// In en, this message translates to:
  /// **'Map from database'**
  String get remoteMapFromDatabase;

  /// No description provided for @remoteMappedFromDatabase.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{Mapped {count} of 1 button} other{Mapped {count} of {total} buttons}}'**
  String remoteMappedFromDatabase(int count, int total);

  /// No description provided for @remoteMapFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mapping failed'**
  String get remoteMapFailedTitle;

  /// No description provided for @remoteMapFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the remote.'**
  String get remoteMapFailed;

  /// No description provided for @remoteMapUndone.
  ///
  /// In en, this message translates to:
  /// **'Mapping undone'**
  String get remoteMapUndone;

  /// No description provided for @remoteMapUndoneText.
  ///
  /// In en, this message translates to:
  /// **'The buttons have their earlier signals back.'**
  String get remoteMapUndoneText;

  /// No description provided for @remoteMapUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Undo failed'**
  String get remoteMapUndoFailed;

  /// No description provided for @remoteNoBlaster.
  ///
  /// In en, this message translates to:
  /// **'This phone has no IR blaster, so sending is unavailable.'**
  String get remoteNoBlaster;

  /// No description provided for @remoteUnmappedHint.
  ///
  /// In en, this message translates to:
  /// **'Outlined buttons are still unmapped'**
  String get remoteUnmappedHint;

  /// No description provided for @remoteNoSignalHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons do nothing until they have a signal'**
  String get remoteNoSignalHint;

  /// No description provided for @remotePlugInReceiver.
  ///
  /// In en, this message translates to:
  /// **'Plug in the receiver to capture buttons'**
  String get remotePlugInReceiver;

  /// No description provided for @newRemotePhotographTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph your remote'**
  String get newRemotePhotographTitle;

  /// No description provided for @newRemotePhotographHint.
  ///
  /// In en, this message translates to:
  /// **'Lay it flat with the buttons facing up, in good light.'**
  String get newRemotePhotographHint;

  /// No description provided for @newRemoteTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get newRemoteTakePhoto;

  /// No description provided for @newRemoteChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get newRemoteChooseGallery;

  /// No description provided for @newRemoteCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera.'**
  String get newRemoteCameraFailed;

  /// No description provided for @newRemoteGalleryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the gallery.'**
  String get newRemoteGalleryFailed;

  /// No description provided for @newRemoteChooseDatabase.
  ///
  /// In en, this message translates to:
  /// **'Choose from database'**
  String get newRemoteChooseDatabase;

  /// No description provided for @devicePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose from database'**
  String get devicePickerTitle;

  /// No description provided for @devicePickerHeading.
  ///
  /// In en, this message translates to:
  /// **'Find your device'**
  String get devicePickerHeading;

  /// No description provided for @devicePickerHint.
  ///
  /// In en, this message translates to:
  /// **'Type the brand, the model or the number on the remote.'**
  String get devicePickerHint;

  /// No description provided for @devicePickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Samsung BN59-01315J'**
  String get devicePickerSearchHint;

  /// No description provided for @devicePickerTypes.
  ///
  /// In en, this message translates to:
  /// **'TYPES'**
  String get devicePickerTypes;

  /// No description provided for @devicePickerBrands.
  ///
  /// In en, this message translates to:
  /// **'BRANDS'**
  String get devicePickerBrands;

  /// No description provided for @devicePickerModels.
  ///
  /// In en, this message translates to:
  /// **'MODELS'**
  String get devicePickerModels;

  /// No description provided for @devicePickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try only the brand.'**
  String get devicePickerNoResults;

  /// No description provided for @devicePickerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the IR database.'**
  String get devicePickerLoadFailed;

  /// No description provided for @devicePickerCodeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 button} other{{count} buttons}}'**
  String devicePickerCodeCount(int count);

  /// No description provided for @devicePickerFills.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{count} of 1 button} other{{count} of {total} buttons}}'**
  String devicePickerFills(int count, int total);

  /// No description provided for @devicePickerModelCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 model} other{{count} models}}'**
  String devicePickerModelCount(int count);

  /// No description provided for @deviceTypeName.
  ///
  /// In en, this message translates to:
  /// **'{type, select, air_purifier{Air purifier} audio_and_video_receiver{AV receiver} bidet{Bidet} blu_ray{Blu-ray player} cable_box{Cable box} camera{Camera} car_multimedia{Car multimedia} cctv{CCTV} cd_player{CD player} clock{Clock} computer{Computer} console{Game console} converter{Converter} digital_sign{Digital sign} dust_collector{Dust collector} dvb_t{DVB-T receiver} dvd_player{DVD player} fan{Fan} fireplace{Fireplace} handicap_ceiling_lift{Ceiling lift} head_unit{Car radio} heater{Heater} humidifier{Humidifier} kvm{KVM switch} laserdisc{LaserDisc player} led_lighting{LED lighting} minidisc{MiniDisc player} miscellaneous{Miscellaneous} monitor{Monitor} multimedia{Multimedia} picture_frame{Picture frame} projector{Projector} soundbar{Soundbar} speaker{Speaker} streaming_device{Streaming device} supersonic{Supersonic} touchscreen_display{Touchscreen display} toy{Toy} tv{TV} tv_tuner{TV tuner} universal_tv_remote{Universal TV remote} vacuum_cleaner{Vacuum cleaner} vcr{VCR} videoconferencing{Videoconferencing} whiteboard{Whiteboard} window_cleaner{Window cleaner} other{{type}}}'**
  String deviceTypeName(String type);

  /// No description provided for @generatingReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this remote'**
  String get generatingReadFailed;

  /// No description provided for @generationKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'Anthropic didn\'t accept your API key'**
  String get generationKeyRejected;

  /// No description provided for @generationNoCredit.
  ///
  /// In en, this message translates to:
  /// **'Your Anthropic account is out of credit or over its spend limit'**
  String get generationNoCredit;

  /// No description provided for @generationRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later.'**
  String get generationRateLimited;

  /// No description provided for @generationFreeQuotaUsed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used this month\'s free generations. Add your own API key in Settings.'**
  String get generationFreeQuotaUsed;

  /// No description provided for @generationIntegrityFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone or app version can\'t use free generations. Add your own API key in Settings.'**
  String get generationIntegrityFailed;

  /// No description provided for @generationGatewayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Free generations are unavailable right now. Try again later or add your own API key.'**
  String get generationGatewayUnavailable;

  /// No description provided for @generatingFindingButtons.
  ///
  /// In en, this message translates to:
  /// **'Finding buttons…'**
  String get generatingFindingButtons;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit remote'**
  String get editorTitle;

  /// No description provided for @editorBlankRemote.
  ///
  /// In en, this message translates to:
  /// **'Start with a blank remote'**
  String get editorBlankRemote;

  /// No description provided for @editorRefineTitle.
  ///
  /// In en, this message translates to:
  /// **'Refine with AI'**
  String get editorRefineTitle;

  /// No description provided for @editorRefineNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What should change? (optional)'**
  String get editorRefineNoteHint;

  /// No description provided for @editorRefineHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to re-check against the photo.'**
  String get editorRefineHelper;

  /// No description provided for @editorRefineAction.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get editorRefineAction;

  /// No description provided for @editorRefineFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refine this remote'**
  String get editorRefineFailed;

  /// No description provided for @editorHintDelete.
  ///
  /// In en, this message translates to:
  /// **'Tap × to delete a component'**
  String get editorHintDelete;

  /// No description provided for @editorHintDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag to add or move · tap a button to edit'**
  String get editorHintDrag;

  /// No description provided for @editorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get editorNameLabel;

  /// No description provided for @editorPaletteButton.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get editorPaletteButton;

  /// No description provided for @editorPaletteWide.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get editorPaletteWide;

  /// No description provided for @editorPaletteNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get editorPaletteNumbers;

  /// No description provided for @editorPaletteDpad.
  ///
  /// In en, this message translates to:
  /// **'D-pad'**
  String get editorPaletteDpad;

  /// No description provided for @editorPaletteVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get editorPaletteVolume;

  /// No description provided for @editorPaletteChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get editorPaletteChannel;

  /// No description provided for @editorPaletteMediaRow.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get editorPaletteMediaRow;

  /// No description provided for @editorPaletteTransportRow.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get editorPaletteTransportRow;

  /// No description provided for @editorPaletteNav.
  ///
  /// In en, this message translates to:
  /// **'Nav'**
  String get editorPaletteNav;

  /// No description provided for @editorPaletteColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get editorPaletteColours;

  /// No description provided for @editorPaletteSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get editorPaletteSettings;

  /// No description provided for @buttonSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit button'**
  String get buttonSheetTitle;

  /// No description provided for @buttonSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get buttonSheetLabel;

  /// No description provided for @buttonSheetText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get buttonSheetText;

  /// No description provided for @buttonSheetTextHint.
  ///
  /// In en, this message translates to:
  /// **'Custom text'**
  String get buttonSheetTextHint;

  /// No description provided for @buttonSheetColour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get buttonSheetColour;

  /// No description provided for @buttonSheetGroupCommon.
  ///
  /// In en, this message translates to:
  /// **'COMMON'**
  String get buttonSheetGroupCommon;

  /// No description provided for @buttonSheetGroupNavigation.
  ///
  /// In en, this message translates to:
  /// **'NAVIGATION'**
  String get buttonSheetGroupNavigation;

  /// No description provided for @buttonSheetGroupTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get buttonSheetGroupTv;

  /// No description provided for @buttonSheetGroupPicture.
  ///
  /// In en, this message translates to:
  /// **'PICTURE'**
  String get buttonSheetGroupPicture;

  /// No description provided for @buttonSheetGroupPlayback.
  ///
  /// In en, this message translates to:
  /// **'PLAYBACK'**
  String get buttonSheetGroupPlayback;

  /// No description provided for @buttonSheetGroupNumbers.
  ///
  /// In en, this message translates to:
  /// **'NUMBERS'**
  String get buttonSheetGroupNumbers;

  /// No description provided for @buttonSheetGroupColours.
  ///
  /// In en, this message translates to:
  /// **'COLOURS'**
  String get buttonSheetGroupColours;

  /// No description provided for @buttonSheetCaptionVolume.
  ///
  /// In en, this message translates to:
  /// **'VOL'**
  String get buttonSheetCaptionVolume;

  /// No description provided for @buttonSheetCaptionChannel.
  ///
  /// In en, this message translates to:
  /// **'CH'**
  String get buttonSheetCaptionChannel;

  /// No description provided for @buttonColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get buttonColorDefault;

  /// No description provided for @buttonColorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get buttonColorOrange;

  /// No description provided for @buttonColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get buttonColorPurple;

  /// No description provided for @buttonColorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get buttonColorWhite;

  /// No description provided for @captureProgress.
  ///
  /// In en, this message translates to:
  /// **'Capture progress'**
  String get captureProgress;

  /// No description provided for @captureTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get captureTitle;

  /// No description provided for @captureStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop capture'**
  String get captureStopTooltip;

  /// Shown when the pressed signal is already assigned to another button.
  ///
  /// In en, this message translates to:
  /// **'That signal is already on Button {number}.'**
  String captureConflict(int number);

  /// No description provided for @capturePressHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Press the highlighted button'**
  String get capturePressHighlighted;

  /// No description provided for @captureUndoClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo clear'**
  String get captureUndoClearTooltip;

  /// No description provided for @captureClearSignalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear signal'**
  String get captureClearSignalTooltip;

  /// No description provided for @captureNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get captureNext;

  /// No description provided for @captureSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get captureSkip;

  /// No description provided for @captureFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get captureFinish;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceHeader.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get settingsAppearanceHeader;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeSystemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone setting'**
  String get settingsThemeSystemTooltip;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsAiHeader.
  ///
  /// In en, this message translates to:
  /// **'AI FEATURES'**
  String get settingsAiHeader;

  /// No description provided for @settingsDataHeader.
  ///
  /// In en, this message translates to:
  /// **'DATA'**
  String get settingsDataHeader;

  /// No description provided for @settingsAboutHeader.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get settingsAboutHeader;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsPrivacyPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicyLabel;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Anthropic API key'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get apiKeyNotSet;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this phone. Usage is billed to your Anthropic account.'**
  String get apiKeyHint;

  /// No description provided for @apiKeyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add key'**
  String get apiKeyAdd;

  /// No description provided for @apiKeyChange.
  ///
  /// In en, this message translates to:
  /// **'Change key'**
  String get apiKeyChange;

  /// No description provided for @apiKeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get apiKeyRemove;

  /// No description provided for @apiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'Key saved'**
  String get apiKeySaved;

  /// No description provided for @apiKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Key removed'**
  String get apiKeyRemoved;

  /// No description provided for @apiKeyRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove the key. Try again.'**
  String get apiKeyRemoveFailed;

  /// No description provided for @apiKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get apiKeyShow;

  /// No description provided for @apiKeyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get apiKeyHide;

  /// No description provided for @apiKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'Anthropic didn\'t accept this key. Check it and try again.'**
  String get apiKeyRejected;

  /// No description provided for @apiKeyUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check the key. Check your connection and try again.'**
  String get apiKeyUnchecked;

  /// No description provided for @apiKeySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the key. Try again.'**
  String get apiKeySaveFailed;

  /// No description provided for @apiKeyGetKey.
  ///
  /// In en, this message translates to:
  /// **'Get a key at console.anthropic.com'**
  String get apiKeyGetKey;

  /// No description provided for @apiKeySave.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get apiKeySave;

  /// No description provided for @apiKeyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking key…'**
  String get apiKeyChecking;

  /// No description provided for @apiKeyInUse.
  ///
  /// In en, this message translates to:
  /// **'Using your own API key'**
  String get apiKeyInUse;

  /// No description provided for @freeQuotaInUse.
  ///
  /// In en, this message translates to:
  /// **'Using free generations'**
  String get freeQuotaInUse;

  /// No description provided for @freeQuotaUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Free generations used up'**
  String get freeQuotaUsedUp;

  /// No description provided for @freeQuotaLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {limit} left this month'**
  String freeQuotaLeft(int left, int limit);

  /// No description provided for @freeQuotaResets.
  ///
  /// In en, this message translates to:
  /// **'Resets on {date}.'**
  String freeQuotaResets(DateTime date);

  /// No description provided for @freeQuotaUseOwnKey.
  ///
  /// In en, this message translates to:
  /// **'Use your own Anthropic API key.'**
  String get freeQuotaUseOwnKey;

  /// No description provided for @transferExport.
  ///
  /// In en, this message translates to:
  /// **'Export remotes'**
  String get transferExport;

  /// No description provided for @transferImport.
  ///
  /// In en, this message translates to:
  /// **'Import remotes'**
  String get transferImport;

  /// No description provided for @transferHint.
  ///
  /// In en, this message translates to:
  /// **'Remotes already on this phone are only replaced by a newer copy.'**
  String get transferHint;

  /// No description provided for @transferExportDone.
  ///
  /// In en, this message translates to:
  /// **'Export done'**
  String get transferExportDone;

  /// No description provided for @transferExported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Exported 1 remote} other{Exported {count} remotes}}'**
  String transferExported(int count);

  /// No description provided for @transferExportNothing.
  ///
  /// In en, this message translates to:
  /// **'No remotes to export'**
  String get transferExportNothing;

  /// No description provided for @transferExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get transferExportFailed;

  /// No description provided for @transferExportFailedText.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file. Try again or pick another place.'**
  String get transferExportFailedText;

  /// No description provided for @transferImportDone.
  ///
  /// In en, this message translates to:
  /// **'Import done'**
  String get transferImportDone;

  /// No description provided for @transferImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get transferImportTitle;

  /// No description provided for @transferImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get transferImportFailed;

  /// No description provided for @transferImportFailedText.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file. Pick a JSON file exported from this app.'**
  String get transferImportFailedText;

  /// No description provided for @transferAllPresent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This remote is already on this phone} other{All {count} remotes are already on this phone}}'**
  String transferAllPresent(int count);

  /// No description provided for @transferImportedPart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 remote} other{Imported {count} remotes}}'**
  String transferImportedPart(int count);

  /// No description provided for @transferUpdatedPart.
  ///
  /// In en, this message translates to:
  /// **'updated {count}'**
  String transferUpdatedPart(int count);

  /// No description provided for @transferUpdatedFirstPart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Updated 1 remote} other{Updated {count} remotes}}'**
  String transferUpdatedFirstPart(int count);

  /// No description provided for @transferUnchangedPart.
  ///
  /// In en, this message translates to:
  /// **'{count} already on this phone'**
  String transferUnchangedPart(int count);

  /// No description provided for @componentSingle.
  ///
  /// In en, this message translates to:
  /// **'{label} button'**
  String componentSingle(String label);

  /// No description provided for @componentPower.
  ///
  /// In en, this message translates to:
  /// **'power button'**
  String get componentPower;

  /// No description provided for @componentNumberPad.
  ///
  /// In en, this message translates to:
  /// **'number pad'**
  String get componentNumberPad;

  /// No description provided for @componentDPad.
  ///
  /// In en, this message translates to:
  /// **'d-pad'**
  String get componentDPad;

  /// No description provided for @componentRocker.
  ///
  /// In en, this message translates to:
  /// **'rocker'**
  String get componentRocker;

  /// No description provided for @componentMediaRow.
  ///
  /// In en, this message translates to:
  /// **'playback row'**
  String get componentMediaRow;

  /// No description provided for @componentTransportRow.
  ///
  /// In en, this message translates to:
  /// **'media row'**
  String get componentTransportRow;

  /// No description provided for @componentNavRow.
  ///
  /// In en, this message translates to:
  /// **'nav row'**
  String get componentNavRow;

  /// No description provided for @componentColorRow.
  ///
  /// In en, this message translates to:
  /// **'colour row'**
  String get componentColorRow;

  /// No description provided for @labelNone.
  ///
  /// In en, this message translates to:
  /// **'Unlabelled'**
  String get labelNone;

  /// No description provided for @labelPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get labelPower;

  /// No description provided for @labelMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get labelMute;

  /// No description provided for @labelVolUp.
  ///
  /// In en, this message translates to:
  /// **'Volume up'**
  String get labelVolUp;

  /// No description provided for @labelVolDown.
  ///
  /// In en, this message translates to:
  /// **'Volume down'**
  String get labelVolDown;

  /// No description provided for @labelChUp.
  ///
  /// In en, this message translates to:
  /// **'Channel up'**
  String get labelChUp;

  /// No description provided for @labelChDown.
  ///
  /// In en, this message translates to:
  /// **'Channel down'**
  String get labelChDown;

  /// No description provided for @labelUp.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get labelUp;

  /// No description provided for @labelDown.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get labelDown;

  /// No description provided for @labelLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get labelLeft;

  /// No description provided for @labelRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get labelRight;

  /// No description provided for @labelOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get labelOk;

  /// No description provided for @labelBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get labelBack;

  /// No description provided for @labelHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get labelHome;

  /// No description provided for @labelMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get labelMenu;

  /// No description provided for @labelExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get labelExit;

  /// No description provided for @labelSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get labelSettings;

  /// No description provided for @labelPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get labelPlay;

  /// No description provided for @labelPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get labelPause;

  /// No description provided for @labelPlayPause.
  ///
  /// In en, this message translates to:
  /// **'Play/pause'**
  String get labelPlayPause;

  /// No description provided for @labelStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get labelStop;

  /// No description provided for @labelRewind.
  ///
  /// In en, this message translates to:
  /// **'Rewind'**
  String get labelRewind;

  /// No description provided for @labelFastForward.
  ///
  /// In en, this message translates to:
  /// **'Fast forward'**
  String get labelFastForward;

  /// No description provided for @labelPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get labelPrevious;

  /// No description provided for @labelNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get labelNext;

  /// No description provided for @labelRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get labelRecord;

  /// No description provided for @labelRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get labelRed;

  /// No description provided for @labelGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get labelGreen;

  /// No description provided for @labelYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get labelYellow;

  /// No description provided for @labelBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get labelBlue;

  /// No description provided for @labelInput.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get labelInput;

  /// No description provided for @labelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get labelInfo;

  /// No description provided for @labelGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get labelGuide;

  /// No description provided for @labelChannelList.
  ///
  /// In en, this message translates to:
  /// **'Channel list'**
  String get labelChannelList;

  /// No description provided for @labelRecall.
  ///
  /// In en, this message translates to:
  /// **'Last channel'**
  String get labelRecall;

  /// No description provided for @labelTeletext.
  ///
  /// In en, this message translates to:
  /// **'Teletext'**
  String get labelTeletext;

  /// No description provided for @labelSubtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get labelSubtitles;

  /// No description provided for @labelSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get labelSleep;

  /// No description provided for @labelFavourite.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get labelFavourite;

  /// No description provided for @labelAspect.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get labelAspect;

  /// No description provided for @labelPictureMode.
  ///
  /// In en, this message translates to:
  /// **'Picture mode'**
  String get labelPictureMode;

  /// No description provided for @labelPip.
  ///
  /// In en, this message translates to:
  /// **'Picture in picture'**
  String get labelPip;

  /// No description provided for @labelTv.
  ///
  /// In en, this message translates to:
  /// **'TV'**
  String get labelTv;

  /// No description provided for @labelApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get labelApps;

  /// No description provided for @labelOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get labelOptions;

  /// No description provided for @labelSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get labelSearch;

  /// No description provided for @labelPageUp.
  ///
  /// In en, this message translates to:
  /// **'Page up'**
  String get labelPageUp;

  /// No description provided for @labelPageDown.
  ///
  /// In en, this message translates to:
  /// **'Page down'**
  String get labelPageDown;

  /// No description provided for @labelRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get labelRepeat;

  /// No description provided for @labelLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get labelLive;

  /// No description provided for @labelBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get labelBluetooth;

  /// No description provided for @labelBrighter.
  ///
  /// In en, this message translates to:
  /// **'Brighter'**
  String get labelBrighter;

  /// No description provided for @labelDimmer.
  ///
  /// In en, this message translates to:
  /// **'Dimmer'**
  String get labelDimmer;

  /// No description provided for @labelTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get labelTimer;

  /// No description provided for @labelDigit.
  ///
  /// In en, this message translates to:
  /// **'Digit {digit}'**
  String labelDigit(int digit);

  /// No description provided for @illustrationFrame.
  ///
  /// In en, this message translates to:
  /// **'A remote lying flat inside a camera frame'**
  String get illustrationFrame;

  /// No description provided for @illustrationPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the remote'**
  String get illustrationPhoto;

  /// No description provided for @illustrationScanning.
  ///
  /// In en, this message translates to:
  /// **'Photo of the remote with the button groups found so far outlined'**
  String get illustrationScanning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
