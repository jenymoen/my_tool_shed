// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'Mitt Verktøyskur';

  @override
  String get dashboard => 'Dashbord';

  @override
  String get allTools => 'Alle verktøy';

  @override
  String get community => 'Fellesskap';

  @override
  String get communityTitle => 'Fellesskap';

  @override
  String get profile => 'Profil';

  @override
  String get myProfile => 'Min profil';

  @override
  String get settings => 'Innstillinger';

  @override
  String get logout => 'Logg ut';

  @override
  String get cancel => 'Avbryt';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Ferdig';

  @override
  String get save => 'Lagre';

  @override
  String get saveChanges => 'Lagre endringer';

  @override
  String get add => 'Legg til';

  @override
  String get edit => 'Rediger';

  @override
  String get delete => 'Slett';

  @override
  String get remove => 'Fjern';

  @override
  String get retry => 'Prøv igjen';

  @override
  String get dismiss => 'Lukk';

  @override
  String get submit => 'Send inn';

  @override
  String get language => 'Språk';

  @override
  String get english => 'Engelsk';

  @override
  String get spanish => 'Spansk';

  @override
  String get french => 'Fransk';

  @override
  String get norwegian => 'Norsk';

  @override
  String get login => 'Logg inn';

  @override
  String get signUp => 'Registrer deg';

  @override
  String get email => 'E-post';

  @override
  String get password => 'Passord';

  @override
  String get forgotPassword => 'Glemt passord?';

  @override
  String get resetPassword => 'Tilbakestill passord';

  @override
  String get sendResetLink => 'Send tilbakestillingslenke';

  @override
  String get passwordResetEmailSent =>
      'E-post for tilbakestilling av passord er sendt. Sjekk innboksen din.';

  @override
  String get signInWithGoogle => 'Logg inn med Google';

  @override
  String get enterValidEmail => 'Skriv inn en gyldig e-postadresse';

  @override
  String get enterPassword => 'Skriv inn passordet ditt';

  @override
  String get passwordMinLength => 'Passordet må være minst 6 tegn';

  @override
  String get googleSignInCancelled => 'Google-innlogging ble avbrutt.';

  @override
  String get borrowTool => 'Lån ut verktøy';

  @override
  String get returnTool => 'Registrer retur';

  @override
  String get selectToolToBorrow => 'Velg verktøy for utlån';

  @override
  String get borrowerName => 'Låntakers navn';

  @override
  String get phoneNumber => 'Telefonnummer';

  @override
  String get startDate => 'Startdato';

  @override
  String get returnDate => 'Returdato';

  @override
  String get endDate => 'Sluttdato';

  @override
  String get selectDate => 'Velg dato';

  @override
  String get selectStartDate => 'Velg startdato';

  @override
  String get selectReturnDate => 'Velg returdato';

  @override
  String get enterBorrowerManually => 'Skriv inn låntaker manuelt';

  @override
  String get chooseCommunityMember => 'Velg et fellesskapsmedlem';

  @override
  String get enterBorrowerName => 'Skriv inn låntakers navn';

  @override
  String get enterBorrowerPhone => 'Skriv inn låntakers telefon';

  @override
  String get enterBorrowerEmail => 'Skriv inn låntakers e-post';

  @override
  String get borrowNotes => 'Lånenotater';

  @override
  String get returnNotes => 'Returnotater';

  @override
  String get addBorrowNotes => 'Legg til notater om utlånet';

  @override
  String get addReturnNotes => 'Legg til notater om returen';

  @override
  String get viewBorrowHistory => 'Se lånehistorikk';

  @override
  String get markAsBorrowed => 'Registrer utlån';

  @override
  String get markAsReturned => 'Merk som levert tilbake';

  @override
  String get noToolsYet => 'Ingen verktøy ennå. Legg til ditt første verktøy!';

  @override
  String get noToolsAvailable => 'Ingen verktøy er utlånt akkurat nå.';

  @override
  String get allToolsBorrowedOrEmpty =>
      'Alle verktøyene dine er allerede utlånt, eller du har ikke lagt til noen verktøy ennå.';

  @override
  String get overdue => 'Forfalt';

  @override
  String get dueSoon => 'Forfaller snart';

  @override
  String get otherBorrowedItems => 'Andre utlånte verktøy';

  @override
  String get borrowed => 'Utlånt';

  @override
  String get available => 'Tilgjengelig';

  @override
  String days(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dager',
      one: '1 dag',
      zero: 'i dag',
    );
    return '$_temp0';
  }

  @override
  String overdueBy(String days) {
    return 'Forfalt med $days';
  }

  @override
  String dueIn(String days) {
    return 'Forfaller: $days';
  }

  @override
  String brand(String brand) {
    return 'Merke: $brand';
  }

  @override
  String categoryValue(String category) {
    return 'Kategori: $category';
  }

  @override
  String borrowedBy(String name) {
    return 'Lånt av: $name';
  }

  @override
  String returnBy(String date) {
    return 'Leveres innen: $date';
  }

  @override
  String toolLentSuccess(String toolName, String borrowerName) {
    return '«$toolName» er lånt ut til $borrowerName.';
  }

  @override
  String toolReturnedSuccess(String toolName) {
    return '«$toolName» er registrert levert tilbake.';
  }

  @override
  String errorLoadingTools(String error) {
    return 'Feil ved lasting av verktøy: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Feil ved lasting av data: $error';
  }

  @override
  String errorBorrowingTool(String error) {
    return 'Feil ved registrering av utlån: $error';
  }

  @override
  String errorReturningTool(String error) {
    return 'Feil ved registrering av retur: $error';
  }

  @override
  String get addNewTool => 'Legg til nytt verktøy';

  @override
  String get addTool => 'Legg til verktøy';

  @override
  String get editTool => 'Rediger verktøy';

  @override
  String editToolTitle(String toolName) {
    return 'Rediger $toolName';
  }

  @override
  String get deleteTool => 'Slett verktøy';

  @override
  String deleteToolConfirmation(String toolName) {
    return 'Er du sikker på at du vil slette «$toolName»? Dette sletter også lånehistorikken og fjerner verktøyet fra fellesskapsdeling.';
  }

  @override
  String get toolName => 'Verktøynavn';

  @override
  String get enterToolName => 'Skriv inn verktøynavn';

  @override
  String get pleaseEnterToolName => 'Vennligst skriv inn et verktøynavn';

  @override
  String get brandLabel => 'Merke';

  @override
  String get selectBrandOptional => 'Velg merke (valgfritt)';

  @override
  String get selectImage => 'Velg bilde';

  @override
  String get changeImage => 'Bytt bilde';

  @override
  String get takePicture => 'Ta bilde';

  @override
  String get takeNewPicture => 'Ta nytt bilde';

  @override
  String toolAddedSuccess(String toolName) {
    return '«$toolName» ble lagt til.';
  }

  @override
  String toolUpdatedSuccess(String toolName) {
    return '«$toolName» ble oppdatert.';
  }

  @override
  String toolDeletedSuccess(String toolName) {
    return '«$toolName» ble slettet.';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Kunne ikke velge bilde: $error';
  }

  @override
  String failedToUploadImage(String error) {
    return 'Kunne ikke laste opp bilde: $error';
  }

  @override
  String failedToAddTool(String error) {
    return 'Kunne ikke legge til verktøy: $error';
  }

  @override
  String failedToUpdateTool(String error) {
    return 'Kunne ikke oppdatere verktøy: $error';
  }

  @override
  String failedToDeleteTool(String error) {
    return 'Kunne ikke slette verktøy: $error';
  }

  @override
  String get fullName => 'Fullt navn';

  @override
  String get pleaseEnterFullName => 'Vennligst skriv inn fullt navn';

  @override
  String get saveProfile => 'Lagre profil';

  @override
  String get profileUpdatedSuccess => 'Profilen ble oppdatert!';

  @override
  String errorUpdatingProfile(String error) {
    return 'Feil ved oppdatering av profil: $error';
  }

  @override
  String emailValue(String email) {
    return 'E-post: $email';
  }

  @override
  String get notAvailable => 'Ikke tilgjengelig';

  @override
  String get noEmailAvailable => 'Ingen e-post tilgjengelig';

  @override
  String get noEmailProvided => 'Ingen e-post oppgitt';

  @override
  String get defaultUser => 'Bruker';

  @override
  String get members => 'Medlemmer';

  @override
  String get tools => 'Verktøy';

  @override
  String get trustNetwork => 'Tillitsnettverk';

  @override
  String get recommendations => 'Anbefalinger';

  @override
  String get searchTools => 'Søk etter verktøy...';

  @override
  String get sortTools => 'Sorter verktøy';

  @override
  String get sortByRating => 'Sorter etter vurdering';

  @override
  String get sortByName => 'Sorter etter navn';

  @override
  String get sortByBrand => 'Sorter etter merke';

  @override
  String get noToolsFound => 'Ingen verktøy funnet';

  @override
  String get tryAdjustingSearchOrFilters =>
      'Prøv å justere søket eller filtrene';

  @override
  String get searchMembers => 'Søk etter medlemmer...';

  @override
  String get searchCommunityMembers => 'Søk i fellesskapsmedlemmer...';

  @override
  String get noMembersFound => 'Ingen medlemmer funnet';

  @override
  String get noMembersMatchSearch => 'Ingen medlemmer samsvarer med søket ditt';

  @override
  String get addTrustedMember => 'Legg til betrodd medlem';

  @override
  String get addMember => 'Legg til medlem';

  @override
  String get editProfile => 'Rediger profil';

  @override
  String get editMyProfile => 'Rediger min profil';

  @override
  String get name => 'Navn';

  @override
  String get nameRequired => 'Navn er påkrevd';

  @override
  String get phone => 'Telefon';

  @override
  String get address => 'Adresse';

  @override
  String get bio => 'Bio';

  @override
  String get about => 'Om';

  @override
  String get enterYourName => 'Skriv inn navnet ditt';

  @override
  String get enterYourEmail => 'Skriv inn e-posten din';

  @override
  String get enterYourPhone => 'Skriv inn telefonnummeret ditt';

  @override
  String get enterYourAddress => 'Skriv inn adressen din';

  @override
  String get tellUsAboutYourself => 'Fortell litt om deg selv';

  @override
  String memberAddedToTrust(String memberName) {
    return '$memberName ble lagt til i tillitsnettverket ditt';
  }

  @override
  String get memberRemovedFromTrust =>
      'Medlemmet ble fjernet fra tillitsnettverket';

  @override
  String get addToTrustNetwork => 'Legg til i tillitsnettverk';

  @override
  String get removeFromTrustNetwork => 'Fjern fra tillitsnettverk';

  @override
  String errorUpdatingTrust(String error) {
    return 'Feil ved oppdatering av tillitsstatus: $error';
  }

  @override
  String trustedByCount(int count) {
    return 'Stolt på av $count medlemmer';
  }

  @override
  String trustNetworkSummary(int trustedByCount, int trustsCount) {
    return 'Stolt på av $trustedByCount medlemmer • Stoler på $trustsCount medlemmer';
  }

  @override
  String get availableTools => 'Tilgjengelige verktøy';

  @override
  String get noToolsAvailableForBorrowing =>
      'Ingen verktøy tilgjengelig for lån';

  @override
  String get trustedMembersTab => 'Betrodde medlemmer';

  @override
  String get trustedByTab => 'Stoler på meg';

  @override
  String get noTrustedMembers =>
      'Du har ikke lagt til noen betrodde medlemmer ennå';

  @override
  String get noMembersTrustYou =>
      'Ingen medlemmer har lagt deg til som betrodd ennå';

  @override
  String get noRecommendedToolsYet => 'Ingen anbefalte verktøy ennå';

  @override
  String get recommendedToolsHint =>
      'Verktøy dukker opp her etter hvert som du bygger tillit med andre medlemmer';

  @override
  String ratingsCount(int count) {
    return '($count vurderinger)';
  }

  @override
  String ratingValue(String rating) {
    return 'Vurdering: $rating';
  }

  @override
  String get owner => 'Eier';

  @override
  String get location => 'Plassering';

  @override
  String get condition => 'Tilstand';

  @override
  String get lastMaintenance => 'Siste vedlikehold';

  @override
  String get maintenanceNotes => 'Vedlikeholdsnotater';

  @override
  String get availableForCommunity => 'Tilgjengelig for fellesskapet';

  @override
  String get currentlyBorrowedOut => 'Utlånt for øyeblikket';

  @override
  String get borrowRequestsRequireApproval =>
      'Låneforespørsler krever godkjenning';

  @override
  String get openForImmediateBorrowing => 'Åpen for direkte utlån';

  @override
  String get ratingsAndReviews => 'Vurderinger og omtaler';

  @override
  String get noRatingsYet => 'Ingen vurderinger ennå';

  @override
  String ratedByOn(String raterName, String date) {
    return 'Av $raterName den $date';
  }

  @override
  String get requestToBorrow => 'Be om å låne';

  @override
  String requestToBorrowTitle(String toolName) {
    return 'Be om å låne $toolName';
  }

  @override
  String get notesOptional => 'Notater (valgfritt)';

  @override
  String get borrowRequestNotesHint =>
      'Legg til nyttig informasjon om låneforespørselen';

  @override
  String get submitRequest => 'Send forespørsel';

  @override
  String get borrowRequestSubmitted => 'Låneforespørsel er sendt';

  @override
  String failedToSubmitBorrowRequest(String error) {
    return 'Kunne ikke sende låneforespørsel: $error';
  }

  @override
  String get communitySharingSettings => 'Innstillinger for fellesskapsdeling';

  @override
  String get requireApproval => 'Krev godkjenning';

  @override
  String get requireApprovalDescription =>
      'Godkjenn hver låneforespørsel før verktøyet kan lånes ut';

  @override
  String get allowedBorrowers => 'Tillatte låntakere';

  @override
  String get allCommunityMembersCanBorrow =>
      'Alle medlemmer i fellesskapet kan låne dette verktøyet';

  @override
  String get addAllowedBorrowers => 'Legg til tillatte låntakere';

  @override
  String get addBorrower => 'Legg til låntaker';

  @override
  String get makeAvailable => 'Gjør tilgjengelig';

  @override
  String get stopSharing => 'Stopp deling';

  @override
  String get toolAvailableForCommunity =>
      'Verktøyet er nå tilgjengelig for fellesskapsdeling';

  @override
  String get failedToUpdateSettings =>
      'Kunne ikke oppdatere delingsinnstillinger';

  @override
  String get noPermissionToUpdate =>
      'Du har ikke tillatelse til å oppdatere dette verktøyet';

  @override
  String get toolNotFound => 'Verktøyet ble ikke funnet i databasen';

  @override
  String get networkError => 'Nettverksfeil. Sjekk internettforbindelsen din';

  @override
  String get removeFromCommunity => 'Fjern fra fellesskapet';

  @override
  String get removeFromCommunityConfirmation =>
      'Er du sikker på at du vil fjerne dette verktøyet fra fellesskapsdeling? Andre medlemmer vil ikke lenger kunne låne det.';

  @override
  String get toolRemovedFromSharing =>
      'Verktøyet ble fjernet fra fellesskapsdeling';

  @override
  String get failedToRemoveFromCommunity =>
      'Kunne ikke fjerne verktøyet fra fellesskapet';

  @override
  String get appearance => 'Utseende';

  @override
  String get themeSystem => 'Følg systemet';

  @override
  String get themeLight => 'Lys modus';

  @override
  String get themeDark => 'Mørk modus';

  @override
  String get personalizedAds => 'Tilpassede annonser';

  @override
  String get personalizedAdsSubtitle =>
      'Tillat tilpassede annonser på mobil (slå av for ikke-tilpassede annonser)';

  @override
  String get appVersion => 'Appversjon';

  @override
  String get dangerZone => 'Konto og personvern';

  @override
  String get deleteAccount => 'Slett konto';

  @override
  String get deleteAccountSubtitle =>
      'Slett kontoen din, verktøyene dine og fellesskapsprofilen permanent';

  @override
  String get deleteAccountConfirmTitle => 'Slette kontoen permanent?';

  @override
  String get deleteAccountConfirmBody =>
      'Dette sletter alle verktøyene dine, lånehistorikk og profildata permanent. Handlingen kan ikke angres.';

  @override
  String get deleteAccountRequiresRecentLogin =>
      'Av sikkerhetshensyn må du logge ut, logge inn på nytt og prøve å slette kontoen igjen.';

  @override
  String get accountDeletedSuccess => 'Kontoen din er slettet.';

  @override
  String errorDeletingAccount(String error) {
    return 'Kunne ikke slette konto: $error';
  }

  @override
  String get totalToolsCount => 'Totalt';

  @override
  String get borrowedCountLabel => 'Utlånt';

  @override
  String get dueSoonCountLabel => 'Snart forfall';

  @override
  String get overdueCountLabel => 'Forfalt';

  @override
  String get allToolsInShedTitle => 'Alle verktøy er trygt på plass i skuret!';

  @override
  String get allToolsInShedSubtitle =>
      'Når du låner ut et verktøy, vises forfallsdatoer og hurtigknapper for kontakt med låntaker her.';

  @override
  String get callBorrower => 'Ring låntaker';

  @override
  String get smsBorrower => 'Send SMS';

  @override
  String get emailBorrower => 'Send e-post';

  @override
  String overdueBannerMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count utlånte verktøy krever oppfølging (forfalt eller forfaller innen 3 dager).',
      one:
          '1 utlånt verktøy krever oppfølging (forfalt eller forfaller innen 3 dager).',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Alle';

  @override
  String get filterShared => 'Delt';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get selectCategoryOptional => 'Velg kategori (valgfritt)';

  @override
  String get catPowerTools => 'Elektroverktøy';

  @override
  String get catHandTools => 'Håndverktøy';

  @override
  String get catGarden => 'Hage og ute';

  @override
  String get catMeasuring => 'Måleverktøy';

  @override
  String get catPainting => 'Maling og overflate';

  @override
  String get catAutomotive => 'Bil og mek';

  @override
  String get catLadders => 'Stiger og stillas';

  @override
  String get catOther => 'Annet';

  @override
  String get condNew => 'Ny';

  @override
  String get condExcellent => 'Utmerket';

  @override
  String get condGood => 'God';

  @override
  String get condFair => 'Brukt';

  @override
  String get condNeedsService => 'Trenger vedlikehold';

  @override
  String get customBrandLabel => 'Egendefinert merkenavn';

  @override
  String get locationHint => 'f.eks. Garasje, Hylle B2';

  @override
  String get notesLabel => 'Notater';

  @override
  String get selectMaintenanceDate => 'Endre dato';

  @override
  String get borrowHistoryTitle => 'Lånehistorikk';

  @override
  String get noBorrowHistoryYet => 'Ingen lånehistorikk registrert ennå.';

  @override
  String borrowedPeriod(String borrowDate, String returnDate) {
    return 'Lånt: $borrowDate • Levert: $returnDate';
  }

  @override
  String get rateTool => 'Gi vurdering';

  @override
  String rateToolTitle(String toolName) {
    return 'Vurder $toolName';
  }

  @override
  String get yourRating => 'Din vurdering';

  @override
  String get reviewCommentOptional => 'Kommentar (valgfritt)';

  @override
  String get returnedOnTime => 'Levert tilbake i tide';

  @override
  String get inGoodCondition => 'Verktøy i god stand';

  @override
  String get submitRating => 'Send vurdering';

  @override
  String get ratingSubmittedSuccess => 'Takk! Vurderingen din er lagret.';

  @override
  String errorSubmittingRating(String error) {
    return 'Kunne ikke lagre vurdering: $error';
  }

  @override
  String get requestsTab => 'Forespørsler';

  @override
  String get incomingRequests => 'Innkommende';

  @override
  String get outgoingRequests => 'Sendte';

  @override
  String get noIncomingRequests => 'Ingen innkommende låneforespørsler.';

  @override
  String get noOutgoingRequests =>
      'Du har ikke sendt noen låneforespørsler ennå.';

  @override
  String requestedBy(String name) {
    return 'Forespurt av: $name';
  }

  @override
  String requestDates(String startDate, String endDate) {
    return '$startDate – $endDate';
  }

  @override
  String get approve => 'Godkjenn';

  @override
  String get decline => 'Avslå';

  @override
  String get statusPending => 'Venter';

  @override
  String get statusApproved => 'Godkjent';

  @override
  String get statusDeclined => 'Avslått';

  @override
  String get requestApprovedSuccess =>
      'Forespørsel godkjent og verktøy registrert som utlånt!';

  @override
  String get requestDeclinedSuccess => 'Forespørsel avslått.';
}
