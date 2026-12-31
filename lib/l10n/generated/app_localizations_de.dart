// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get languageName => 'Deutsch';

  @override
  String get commonDefaultRemoteName => 'Fernbedienung';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonDismiss => 'Schließen';

  @override
  String get commonUndo => 'Rückgängig';

  @override
  String commonDeleteLabel(String name) {
    return '$name löschen';
  }

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonNewRemote => 'Neue Fernbedienung';

  @override
  String get commonRemoteNotFound => 'Fernbedienung nicht gefunden';

  @override
  String get homeTitle => 'Fernbedienungen';

  @override
  String get homeLoadFailed => 'Laden fehlgeschlagen';

  @override
  String get homeDeleteHint => 'Tippe auf ×, um eine Fernbedienung zu löschen';

  @override
  String get homeRemoteDeleted => 'Fernbedienung gelöscht';

  @override
  String get homeRestoreFailedTitle => 'Rückgängig machen fehlgeschlagen';

  @override
  String get homeRestoreFailed =>
      'Die Fernbedienung konnte nicht wiederhergestellt werden.';

  @override
  String homeButtonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tasten',
      one: '1 Taste',
    );
    return '$_temp0';
  }

  @override
  String homeTileLabel(String name, String count) {
    return '$name, $count';
  }

  @override
  String get remoteBack => 'Zurück';

  @override
  String get remoteEdit => 'Bearbeiten';

  @override
  String get remoteCaptureButtons => 'Tasten anlernen';

  @override
  String get remoteMapFromDatabase => 'Aus Datenbank belegen';

  @override
  String remoteMappedFromDatabase(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count von $total Tasten belegt',
      one: '$count von 1 Taste belegt',
    );
    return '$_temp0';
  }

  @override
  String get remoteMapFailedTitle => 'Belegung fehlgeschlagen';

  @override
  String get remoteMapFailed =>
      'Die Fernbedienung konnte nicht gespeichert werden.';

  @override
  String get remoteMapUndone => 'Belegung rückgängig gemacht';

  @override
  String get remoteMapUndoneText =>
      'Die Tasten haben wieder ihre vorherigen Signale.';

  @override
  String get remoteMapUndoFailed => 'Rückgängig machen fehlgeschlagen';

  @override
  String get remoteNoBlaster =>
      'Dieses Handy hat keinen IR-Sender, daher kann nichts gesendet werden.';

  @override
  String get remoteUnmappedHint => 'Umrandete Tasten sind noch nicht belegt';

  @override
  String get remoteNoSignalHint =>
      'Tasten ohne angelerntes Signal reagieren nicht';

  @override
  String get remotePlugInReceiver =>
      'Schließe den Empfänger an, um Tasten anzulernen';

  @override
  String get newRemotePhotographTitle => 'Fotografiere deine Fernbedienung';

  @override
  String get newRemotePhotographHint =>
      'Leg sie bei gutem Licht flach hin, mit den Tasten nach oben.';

  @override
  String get newRemoteTakePhoto => 'Foto aufnehmen';

  @override
  String get newRemoteChooseGallery => 'Aus der Galerie wählen';

  @override
  String get newRemoteCameraFailed =>
      'Die Kamera konnte nicht geöffnet werden.';

  @override
  String get newRemoteGalleryFailed =>
      'Die Galerie konnte nicht geöffnet werden.';

  @override
  String get newRemoteChooseDatabase => 'Aus Datenbank wählen';

  @override
  String get devicePickerTitle => 'Aus Datenbank wählen';

  @override
  String get devicePickerHeading => 'Finde dein Gerät';

  @override
  String get devicePickerHint =>
      'Gib die Marke, das Modell oder die Nummer auf der Fernbedienung ein.';

  @override
  String get devicePickerSearchHint => 'z. B. Samsung BN59-01315J';

  @override
  String get devicePickerTypes => 'GERÄTETYPEN';

  @override
  String get devicePickerBrands => 'MARKEN';

  @override
  String get devicePickerModels => 'MODELLE';

  @override
  String get devicePickerNoResults =>
      'Nichts gefunden. Versuch es nur mit der Marke.';

  @override
  String get devicePickerLoadFailed =>
      'Die IR-Datenbank konnte nicht geladen werden.';

  @override
  String devicePickerCodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tasten',
      one: '1 Taste',
    );
    return '$_temp0';
  }

  @override
  String devicePickerFills(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$count von $total Tasten',
      one: '$count von 1 Taste',
    );
    return '$_temp0';
  }

  @override
  String devicePickerModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle',
      one: '1 Modell',
    );
    return '$_temp0';
  }

  @override
  String deviceTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'air_purifier': 'Luftreiniger',
      'audio_and_video_receiver': 'AV-Receiver',
      'bidet': 'Bidet',
      'blu_ray': 'Blu-ray-Player',
      'cable_box': 'Kabelbox',
      'camera': 'Kamera',
      'car_multimedia': 'Auto-Multimedia',
      'cctv': 'Videoüberwachung',
      'cd_player': 'CD-Player',
      'clock': 'Uhr',
      'computer': 'Computer',
      'console': 'Spielkonsole',
      'converter': 'Konverter',
      'digital_sign': 'Digitale Anzeige',
      'dust_collector': 'Staubabsauger',
      'dvb_t': 'DVB-T-Empfänger',
      'dvd_player': 'DVD-Player',
      'fan': 'Ventilator',
      'fireplace': 'Kamin',
      'handicap_ceiling_lift': 'Deckenlift',
      'head_unit': 'Autoradio',
      'heater': 'Heizung',
      'humidifier': 'Luftbefeuchter',
      'kvm': 'KVM-Switch',
      'laserdisc': 'LaserDisc-Player',
      'led_lighting': 'LED-Beleuchtung',
      'minidisc': 'MiniDisc-Player',
      'miscellaneous': 'Sonstiges',
      'monitor': 'Monitor',
      'multimedia': 'Multimedia',
      'picture_frame': 'Bilderrahmen',
      'projector': 'Beamer',
      'soundbar': 'Soundbar',
      'speaker': 'Lautsprecher',
      'streaming_device': 'Streaming-Gerät',
      'supersonic': 'Supersonic',
      'touchscreen_display': 'Touchscreen-Display',
      'toy': 'Spielzeug',
      'tv': 'Fernseher',
      'tv_tuner': 'TV-Tuner',
      'universal_tv_remote': 'Universal-TV-Fernbedienung',
      'vacuum_cleaner': 'Staubsauger',
      'vcr': 'Videorekorder',
      'videoconferencing': 'Videokonferenz',
      'whiteboard': 'Whiteboard',
      'window_cleaner': 'Fensterreiniger',
      'other': '$type',
    });
    return '$_temp0';
  }

  @override
  String get generatingReadFailed => 'Fernbedienung nicht erkannt';

  @override
  String get generationKeyRejected =>
      'Anthropic hat deinen API-Schlüssel nicht akzeptiert';

  @override
  String get generationNoCredit =>
      'Dein Anthropic-Konto hat kein Guthaben mehr oder hat sein Ausgabenlimit erreicht';

  @override
  String get generationRateLimited =>
      'Zu viele Anfragen. Versuche es später erneut.';

  @override
  String get generationFreeQuotaUsed =>
      'Deine kostenlosen Erstellungen für diesen Monat sind aufgebraucht. Füge in den Einstellungen deinen eigenen API-Schlüssel hinzu.';

  @override
  String get generationIntegrityFailed =>
      'Dieses Handy oder diese App-Version kann keine kostenlosen Erstellungen nutzen. Füge in den Einstellungen deinen eigenen API-Schlüssel hinzu.';

  @override
  String get generationGatewayUnavailable =>
      'Kostenlose Erstellungen sind gerade nicht verfügbar. Versuche es später erneut oder füge deinen eigenen API-Schlüssel hinzu.';

  @override
  String get generatingFindingButtons => 'Tasten werden gesucht…';

  @override
  String get editorTitle => 'Bearbeiten';

  @override
  String get editorBlankRemote => 'Ohne Foto starten';

  @override
  String get editorRefineTitle => 'Mit KI überarbeiten';

  @override
  String get editorRefineNoteHint => 'Was soll sich ändern? (optional)';

  @override
  String get editorRefineHelper =>
      'Lass das Feld leer, um erneut mit dem Foto abzugleichen.';

  @override
  String get editorRefineAction => 'Überarbeiten';

  @override
  String get editorRefineFailed => 'Überarbeiten fehlgeschlagen';

  @override
  String get editorHintDelete => 'Tippe auf ×, um ein Element zu löschen';

  @override
  String get editorHintDrag => 'Ziehe zum Platzieren · Tippe zum Bearbeiten';

  @override
  String get editorNameLabel => 'Name';

  @override
  String get editorPaletteButton => 'Taste';

  @override
  String get editorPaletteWide => 'Breit';

  @override
  String get editorPaletteNumbers => 'Ziffern';

  @override
  String get editorPaletteDpad => 'Steuerkreuz';

  @override
  String get editorPaletteVolume => 'Lautstärke';

  @override
  String get editorPaletteChannel => 'Sender';

  @override
  String get editorPaletteMediaRow => 'Wiedergabe';

  @override
  String get editorPaletteTransportRow => 'Medien';

  @override
  String get editorPaletteNav => 'Navigation';

  @override
  String get editorPaletteColours => 'Farben';

  @override
  String get editorPaletteSettings => 'Setup';

  @override
  String get buttonSheetTitle => 'Taste bearbeiten';

  @override
  String get buttonSheetLabel => 'Beschriftung';

  @override
  String get buttonSheetText => 'Text';

  @override
  String get buttonSheetTextHint => 'Eigener Text';

  @override
  String get buttonSheetColour => 'Farbe';

  @override
  String get buttonSheetGroupCommon => 'ALLGEMEIN';

  @override
  String get buttonSheetGroupNavigation => 'NAVIGATION';

  @override
  String get buttonSheetGroupTv => 'TV';

  @override
  String get buttonSheetGroupPicture => 'BILD';

  @override
  String get buttonSheetGroupPlayback => 'WIEDERGABE';

  @override
  String get buttonSheetGroupNumbers => 'ZAHLEN';

  @override
  String get buttonSheetGroupColours => 'FARBEN';

  @override
  String get buttonSheetCaptionVolume => 'VOL';

  @override
  String get buttonSheetCaptionChannel => 'CH';

  @override
  String get buttonColorDefault => 'Standard';

  @override
  String get buttonColorOrange => 'Orange';

  @override
  String get buttonColorPurple => 'Lila';

  @override
  String get buttonColorWhite => 'Weiß';

  @override
  String get captureProgress => 'Fortschritt beim Anlernen';

  @override
  String get captureTitle => 'Anlernen';

  @override
  String get captureStopTooltip => 'Anlernen beenden';

  @override
  String captureConflict(int number) {
    return 'Dieses Signal ist schon Taste $number zugewiesen.';
  }

  @override
  String get capturePressHighlighted => 'Drücke die markierte Taste';

  @override
  String get captureUndoClearTooltip => 'Rückgängig';

  @override
  String get captureClearSignalTooltip => 'Signal löschen';

  @override
  String get captureNext => 'Weiter';

  @override
  String get captureSkip => 'Überspringen';

  @override
  String get captureFinish => 'Fertig';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAppearanceHeader => 'DARSTELLUNG';

  @override
  String get settingsThemeLabel => 'Design';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeSystemTooltip => 'Systemeinstellung verwenden';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsLanguageLabel => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsAiHeader => 'KI-FUNKTIONEN';

  @override
  String get settingsDataHeader => 'DATEN';

  @override
  String get settingsAboutHeader => 'INFO';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsPrivacyPolicyLabel => 'Datenschutzerklärung';

  @override
  String get apiKeyLabel => 'Anthropic-API-Schlüssel';

  @override
  String get apiKeyNotSet => 'Nicht festgelegt';

  @override
  String get apiKeyHint =>
      'Nur auf diesem Handy gespeichert. Die Nutzung wird deinem Anthropic-Konto berechnet.';

  @override
  String get apiKeyAdd => 'Schlüssel hinzufügen';

  @override
  String get apiKeyChange => 'Schlüssel ändern';

  @override
  String get apiKeyRemove => 'Schlüssel entfernen';

  @override
  String get apiKeySaved => 'Schlüssel gespeichert';

  @override
  String get apiKeyRemoved => 'Schlüssel entfernt';

  @override
  String get apiKeyRemoveFailed =>
      'Der Schlüssel konnte nicht entfernt werden. Versuche es erneut.';

  @override
  String get apiKeyShow => 'Schlüssel anzeigen';

  @override
  String get apiKeyHide => 'Schlüssel verbergen';

  @override
  String get apiKeyRejected =>
      'Anthropic hat diesen Schlüssel nicht akzeptiert. Prüfe ihn und versuche es erneut.';

  @override
  String get apiKeyUnchecked =>
      'Der Schlüssel konnte nicht geprüft werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get apiKeySaveFailed =>
      'Der Schlüssel konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get apiKeyGetKey => 'Schlüssel auf console.anthropic.com holen';

  @override
  String get apiKeySave => 'Schlüssel speichern';

  @override
  String get apiKeyChecking => 'Schlüssel wird geprüft…';

  @override
  String get apiKeyInUse => 'Eigener API-Schlüssel aktiv';

  @override
  String get freeQuotaInUse => 'Kostenlose Erstellungen aktiv';

  @override
  String get freeQuotaUsedUp => 'Kostenlose Erstellungen aufgebraucht';

  @override
  String freeQuotaLeft(int left, int limit) {
    return 'Noch $left von $limit diesen Monat';
  }

  @override
  String freeQuotaResets(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Neue ab dem $dateString.';
  }

  @override
  String get freeQuotaUseOwnKey =>
      'Nutze deinen eigenen Anthropic-API-Schlüssel.';

  @override
  String get transferExport => 'Exportieren';

  @override
  String get transferImport => 'Importieren';

  @override
  String get transferHint =>
      'Beim Import werden vorhandene Fernbedienungen nur durch neuere Versionen ersetzt.';

  @override
  String get transferExportDone => 'Export abgeschlossen';

  @override
  String transferExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fernbedienungen exportiert',
      one: '1 Fernbedienung exportiert',
    );
    return '$_temp0';
  }

  @override
  String get transferExportNothing => 'Nichts zu exportieren';

  @override
  String get transferExportFailed => 'Export fehlgeschlagen';

  @override
  String get transferExportFailedText =>
      'Die Datei konnte nicht gespeichert werden. Versuche es erneut oder wähle einen anderen Speicherort.';

  @override
  String get transferImportDone => 'Import abgeschlossen';

  @override
  String get transferImportTitle => 'Import';

  @override
  String get transferImportFailed => 'Import fehlgeschlagen';

  @override
  String get transferImportFailedText =>
      'Die Datei konnte nicht gelesen werden. Wähle eine JSON-Datei, die aus dieser App exportiert wurde.';

  @override
  String transferAllPresent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Fernbedienungen sind bereits vorhanden',
      one: 'Diese Fernbedienung ist bereits vorhanden',
    );
    return '$_temp0';
  }

  @override
  String transferImportedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fernbedienungen importiert',
      one: '1 Fernbedienung importiert',
    );
    return '$_temp0';
  }

  @override
  String transferUpdatedPart(int count) {
    return '$count aktualisiert';
  }

  @override
  String transferUpdatedFirstPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fernbedienungen aktualisiert',
      one: '1 Fernbedienung aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String transferUnchangedPart(int count) {
    return '$count bereits vorhanden';
  }

  @override
  String componentSingle(String label) {
    return 'Taste $label';
  }

  @override
  String get componentPower => 'Ein/Aus-Taste';

  @override
  String get componentNumberPad => 'Zahlenblock';

  @override
  String get componentDPad => 'Steuerkreuz';

  @override
  String get componentRocker => 'Wippe';

  @override
  String get componentMediaRow => 'Wiedergabetasten';

  @override
  String get componentTransportRow => 'Medientasten';

  @override
  String get componentNavRow => 'Navigationstasten';

  @override
  String get componentColorRow => 'Farbtasten';

  @override
  String get labelNone => 'ohne Beschriftung';

  @override
  String get labelPower => 'Ein/Aus';

  @override
  String get labelMute => 'Stumm';

  @override
  String get labelVolUp => 'Lauter';

  @override
  String get labelVolDown => 'Leiser';

  @override
  String get labelChUp => 'Nächster Sender';

  @override
  String get labelChDown => 'Vorheriger Sender';

  @override
  String get labelUp => 'Nach oben';

  @override
  String get labelDown => 'Nach unten';

  @override
  String get labelLeft => 'Links';

  @override
  String get labelRight => 'Rechts';

  @override
  String get labelOk => 'OK';

  @override
  String get labelBack => 'Zurück';

  @override
  String get labelHome => 'Home';

  @override
  String get labelMenu => 'Menü';

  @override
  String get labelExit => 'Exit';

  @override
  String get labelSettings => 'Einstellungen';

  @override
  String get labelPlay => 'Wiedergabe';

  @override
  String get labelPause => 'Pause';

  @override
  String get labelPlayPause => 'Wiedergabe/Pause';

  @override
  String get labelStop => 'Stopp';

  @override
  String get labelRewind => 'Zurückspulen';

  @override
  String get labelFastForward => 'Vorspulen';

  @override
  String get labelPrevious => 'Vorheriger Titel';

  @override
  String get labelNext => 'Nächster Titel';

  @override
  String get labelRecord => 'Aufnahme';

  @override
  String get labelRed => 'Rot';

  @override
  String get labelGreen => 'Grün';

  @override
  String get labelYellow => 'Gelb';

  @override
  String get labelBlue => 'Blau';

  @override
  String get labelInput => 'Quelle';

  @override
  String get labelInfo => 'Info';

  @override
  String get labelGuide => 'Programmführer';

  @override
  String get labelChannelList => 'Senderliste';

  @override
  String get labelRecall => 'Letzter Sender';

  @override
  String get labelTeletext => 'Videotext';

  @override
  String get labelSubtitles => 'Untertitel';

  @override
  String get labelSleep => 'Sleep-Timer';

  @override
  String get labelFavourite => 'Favoriten';

  @override
  String get labelAspect => 'Bildformat';

  @override
  String get labelPictureMode => 'Bildmodus';

  @override
  String get labelPip => 'Bild im Bild';

  @override
  String get labelTv => 'TV';

  @override
  String get labelApps => 'Apps';

  @override
  String get labelOptions => 'Optionen';

  @override
  String get labelSearch => 'Suche';

  @override
  String get labelPageUp => 'Seite hoch';

  @override
  String get labelPageDown => 'Seite runter';

  @override
  String get labelRepeat => 'Wiederholen';

  @override
  String get labelLive => 'Live';

  @override
  String get labelBluetooth => 'Bluetooth';

  @override
  String get labelBrighter => 'Heller';

  @override
  String get labelDimmer => 'Dunkler';

  @override
  String get labelTimer => 'Timer';

  @override
  String labelDigit(int digit) {
    return 'Ziffer $digit';
  }

  @override
  String get illustrationFrame =>
      'Eine Fernbedienung, die flach in einem Kamerarahmen liegt';

  @override
  String get illustrationPhoto => 'Foto der Fernbedienung';

  @override
  String get illustrationScanning =>
      'Foto der Fernbedienung, auf dem die bisher gefundenen Tastengruppen umrandet sind';
}
