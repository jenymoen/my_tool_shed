// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mon Hangar à Outils';

  @override
  String get dashboard => 'Tableau de Bord';

  @override
  String get allTools => 'Tous les Outils';

  @override
  String get community => 'Communauté';

  @override
  String get communityTitle => 'Communauté';

  @override
  String get profile => 'Profil';

  @override
  String get myProfile => 'Mon Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get logout => 'Déconnexion';

  @override
  String get cancel => 'Annuler';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Terminé';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get add => 'Ajouter';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get remove => 'Retirer';

  @override
  String get retry => 'Réessayer';

  @override
  String get dismiss => 'Fermer';

  @override
  String get submit => 'Valider';

  @override
  String get language => 'Langue';

  @override
  String get english => 'Anglais';

  @override
  String get spanish => 'Espagnol';

  @override
  String get french => 'Français';

  @override
  String get norwegian => 'Norvégien';

  @override
  String get login => 'Connexion';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get resetPassword => 'Réinitialiser le mot de passe';

  @override
  String get sendResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get passwordResetEmailSent =>
      'Un e-mail de réinitialisation a été envoyé. Vérifiez votre boîte de réception.';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get enterValidEmail => 'Veuillez saisir une adresse e-mail valide';

  @override
  String get enterPassword => 'Veuillez saisir votre mot de passe';

  @override
  String get passwordMinLength =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get googleSignInCancelled => 'La connexion Google a été annulée.';

  @override
  String get borrowTool => 'Prêter un Outil';

  @override
  String get returnTool => 'Retourner un Outil';

  @override
  String get selectToolToBorrow => 'Sélectionner un Outil à Prêter';

  @override
  String get borrowerName => 'Nom de l\'Emprunteur';

  @override
  String get phoneNumber => 'Numéro de Téléphone';

  @override
  String get startDate => 'Date de Début';

  @override
  String get returnDate => 'Date de Retour';

  @override
  String get endDate => 'Date de Fin';

  @override
  String get selectDate => 'Sélectionner une Date';

  @override
  String get selectStartDate => 'Sélectionner la date de début';

  @override
  String get selectReturnDate => 'Sélectionner la date de retour';

  @override
  String get enterBorrowerManually => 'Saisir l\'emprunteur manuellement';

  @override
  String get chooseCommunityMember => 'Choisir un membre de la communauté';

  @override
  String get enterBorrowerName => 'Entrer le nom de l\'emprunteur';

  @override
  String get enterBorrowerPhone => 'Entrer le téléphone de l\'emprunteur';

  @override
  String get enterBorrowerEmail => 'Entrer l\'e-mail de l\'emprunteur';

  @override
  String get borrowNotes => 'Notes d\'Emprunt';

  @override
  String get returnNotes => 'Notes de Retour';

  @override
  String get addBorrowNotes => 'Ajouter des notes sur l\'emprunt';

  @override
  String get addReturnNotes => 'Ajouter des notes sur le retour';

  @override
  String get viewBorrowHistory => 'Voir l\'Historique des Emprunts';

  @override
  String get markAsBorrowed => 'Marquer comme Prêté';

  @override
  String get markAsReturned => 'Marquer comme Retourné';

  @override
  String get noToolsYet => 'Pas encore d\'outils. Ajoutez-en !';

  @override
  String get noToolsAvailable => 'Aucun outil n\'est actuellement prêté.';

  @override
  String get allToolsBorrowedOrEmpty =>
      'Tous vos outils sont actuellement prêtés ou vous n\'avez encore ajouté aucun outil.';

  @override
  String get overdue => 'En Retard';

  @override
  String get dueSoon => 'À Rendre Bientôt';

  @override
  String get otherBorrowedItems => 'Autres Articles Prêtés';

  @override
  String get borrowed => 'Prêté';

  @override
  String get available => 'Disponible';

  @override
  String days(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
      zero: 'aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String overdueBy(String days) {
    return 'En retard de $days';
  }

  @override
  String dueIn(String days) {
    return 'Échéance : $days';
  }

  @override
  String brand(String brand) {
    return 'Marque : $brand';
  }

  @override
  String categoryValue(String category) {
    return 'Catégorie : $category';
  }

  @override
  String borrowedBy(String name) {
    return 'Emprunté par : $name';
  }

  @override
  String returnBy(String date) {
    return 'Retourner avant le : $date';
  }

  @override
  String toolLentSuccess(String toolName, String borrowerName) {
    return '« $toolName » prêté à $borrowerName.';
  }

  @override
  String toolReturnedSuccess(String toolName) {
    return '« $toolName » marqué comme retourné.';
  }

  @override
  String errorLoadingTools(String error) {
    return 'Erreur lors du chargement des outils : $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Erreur lors du chargement des données : $error';
  }

  @override
  String errorBorrowingTool(String error) {
    return 'Erreur lors du prêt de l\'outil : $error';
  }

  @override
  String errorReturningTool(String error) {
    return 'Erreur lors du retour de l\'outil : $error';
  }

  @override
  String get addNewTool => 'Ajouter un Nouvel Outil';

  @override
  String get addTool => 'Ajouter un Outil';

  @override
  String get editTool => 'Modifier l\'Outil';

  @override
  String editToolTitle(String toolName) {
    return 'Modifier $toolName';
  }

  @override
  String get deleteTool => 'Supprimer l\'Outil';

  @override
  String deleteToolConfirmation(String toolName) {
    return 'Voulez-vous vraiment supprimer « $toolName » ? Cela supprimera également son historique et le retirera du partage communautaire.';
  }

  @override
  String get toolName => 'Nom de l\'Outil';

  @override
  String get enterToolName => 'Saisir le nom de l\'outil';

  @override
  String get pleaseEnterToolName => 'Veuillez saisir un nom d\'outil';

  @override
  String get brandLabel => 'Marque';

  @override
  String get selectBrandOptional => 'Sélectionner une marque (optionnel)';

  @override
  String get selectImage => 'Choisir une Image';

  @override
  String get changeImage => 'Changer l\'Image';

  @override
  String get takePicture => 'Prendre une Photo';

  @override
  String get takeNewPicture => 'Prendre une Nouvelle Photo';

  @override
  String toolAddedSuccess(String toolName) {
    return '« $toolName » ajouté avec succès.';
  }

  @override
  String toolUpdatedSuccess(String toolName) {
    return '« $toolName » mis à jour avec succès.';
  }

  @override
  String toolDeletedSuccess(String toolName) {
    return '« $toolName » supprimé avec succès.';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Impossible de sélectionner l\'image : $error';
  }

  @override
  String failedToUploadImage(String error) {
    return 'Échec de l\'envoi de l\'image : $error';
  }

  @override
  String failedToAddTool(String error) {
    return 'Échec de l\'ajout de l\'outil : $error';
  }

  @override
  String failedToUpdateTool(String error) {
    return 'Échec de la mise à jour de l\'outil : $error';
  }

  @override
  String failedToDeleteTool(String error) {
    return 'Échec de la suppression de l\'outil : $error';
  }

  @override
  String get fullName => 'Nom Complet';

  @override
  String get pleaseEnterFullName => 'Veuillez saisir votre nom complet';

  @override
  String get saveProfile => 'Enregistrer le Profil';

  @override
  String get profileUpdatedSuccess => 'Profil mis à jour avec succès !';

  @override
  String errorUpdatingProfile(String error) {
    return 'Erreur lors de la mise à jour du profil : $error';
  }

  @override
  String emailValue(String email) {
    return 'E-mail : $email';
  }

  @override
  String get notAvailable => 'Non disponible';

  @override
  String get noEmailAvailable => 'Aucun e-mail disponible';

  @override
  String get noEmailProvided => 'Aucun e-mail fourni';

  @override
  String get defaultUser => 'Utilisateur';

  @override
  String get members => 'Membres';

  @override
  String get tools => 'Outils';

  @override
  String get trustNetwork => 'Réseau de Confiance';

  @override
  String get recommendations => 'Recommandations';

  @override
  String get searchTools => 'Rechercher des outils...';

  @override
  String get sortTools => 'Trier les outils';

  @override
  String get sortByRating => 'Trier par Note';

  @override
  String get sortByName => 'Trier par Nom';

  @override
  String get sortByBrand => 'Trier par Marque';

  @override
  String get noToolsFound => 'Aucun outil trouvé';

  @override
  String get tryAdjustingSearchOrFilters =>
      'Essayez d\'ajuster votre recherche ou vos filtres';

  @override
  String get searchMembers => 'Rechercher des membres...';

  @override
  String get searchCommunityMembers =>
      'Rechercher des membres de la communauté...';

  @override
  String get noMembersFound => 'Aucun membre trouvé';

  @override
  String get noMembersMatchSearch =>
      'Aucun membre ne correspond à votre recherche';

  @override
  String get addTrustedMember => 'Ajouter un Membre de Confiance';

  @override
  String get addMember => 'Ajouter un Membre';

  @override
  String get editProfile => 'Modifier le Profil';

  @override
  String get editMyProfile => 'Modifier Mon Profil';

  @override
  String get name => 'Nom';

  @override
  String get nameRequired => 'Le nom est requis';

  @override
  String get phone => 'Téléphone';

  @override
  String get address => 'Adresse';

  @override
  String get bio => 'Bio';

  @override
  String get about => 'À propos';

  @override
  String get enterYourName => 'Saisissez votre nom';

  @override
  String get enterYourEmail => 'Saisissez votre e-mail';

  @override
  String get enterYourPhone => 'Saisissez votre numéro de téléphone';

  @override
  String get enterYourAddress => 'Saisissez votre adresse';

  @override
  String get tellUsAboutYourself => 'Parlez-nous de vous';

  @override
  String memberAddedToTrust(String memberName) {
    return '$memberName ajouté à votre réseau de confiance';
  }

  @override
  String get memberRemovedFromTrust => 'Membre retiré du réseau de confiance';

  @override
  String get addToTrustNetwork => 'Ajouter au réseau de confiance';

  @override
  String get removeFromTrustNetwork => 'Retirer du réseau de confiance';

  @override
  String errorUpdatingTrust(String error) {
    return 'Erreur de mise à jour de la confiance : $error';
  }

  @override
  String trustedByCount(int count) {
    return 'Approuvé par $count membres';
  }

  @override
  String trustNetworkSummary(int trustedByCount, int trustsCount) {
    return 'Approuvé par $trustedByCount membres • Fait confiance à $trustsCount membres';
  }

  @override
  String get availableTools => 'Outils Disponibles';

  @override
  String get noToolsAvailableForBorrowing =>
      'Aucun outil disponible à l\'emprunt';

  @override
  String get trustedMembersTab => 'Membres de Confiance';

  @override
  String get trustedByTab => 'Me Font Confiance';

  @override
  String get noTrustedMembers =>
      'Vous ne faites encore confiance à aucun membre';

  @override
  String get noMembersTrustYou => 'Aucun membre ne vous fait encore confiance';

  @override
  String get noRecommendedToolsYet => 'Aucun outil recommandé pour le moment';

  @override
  String get recommendedToolsHint =>
      'Les outils apparaîtront ici à mesure que vous bâtirez la confiance avec d\'autres membres';

  @override
  String ratingsCount(int count) {
    return '($count avis)';
  }

  @override
  String ratingValue(String rating) {
    return 'Note : $rating';
  }

  @override
  String get owner => 'Propriétaire';

  @override
  String get location => 'Emplacement';

  @override
  String get condition => 'État';

  @override
  String get lastMaintenance => 'Dernier Entretien';

  @override
  String get maintenanceNotes => 'Notes d\'Entretien';

  @override
  String get availableForCommunity => 'Disponible pour la Communauté';

  @override
  String get currentlyBorrowedOut => 'Actuellement Prêté';

  @override
  String get borrowRequestsRequireApproval =>
      'Les demandes d\'emprunt nécessitent une approbation';

  @override
  String get openForImmediateBorrowing => 'Ouvert pour emprunt immédiat';

  @override
  String get ratingsAndReviews => 'Évaluations et Avis';

  @override
  String get noRatingsYet => 'Pas encore d\'évaluations';

  @override
  String ratedByOn(String raterName, String date) {
    return 'Par $raterName le $date';
  }

  @override
  String get requestToBorrow => 'Demander à Emprunter';

  @override
  String requestToBorrowTitle(String toolName) {
    return 'Demander à Emprunter $toolName';
  }

  @override
  String get notesOptional => 'Notes (Optionnel)';

  @override
  String get borrowRequestNotesHint =>
      'Ajoutez toute information supplémentaire concernant votre demande';

  @override
  String get submitRequest => 'Envoyer la Demande';

  @override
  String get borrowRequestSubmitted => 'Demande d\'emprunt envoyée';

  @override
  String failedToSubmitBorrowRequest(String error) {
    return 'Échec de l\'envoi de la demande : $error';
  }

  @override
  String get communitySharingSettings => 'Paramètres de Partage Communautaire';

  @override
  String get requireApproval => 'Exiger une Approbation';

  @override
  String get requireApprovalDescription =>
      'Approuver chaque demande avant d\'autoriser l\'emprunt';

  @override
  String get allowedBorrowers => 'Emprunteurs Autorisés';

  @override
  String get allCommunityMembersCanBorrow =>
      'Tous les membres de la communauté peuvent emprunter cet outil';

  @override
  String get addAllowedBorrowers => 'Ajouter des Emprunteurs Autorisés';

  @override
  String get addBorrower => 'Ajouter un Emprunteur';

  @override
  String get makeAvailable => 'Rendre Disponible';

  @override
  String get stopSharing => 'Arrêter le Partage';

  @override
  String get toolAvailableForCommunity =>
      'L\'outil est maintenant disponible pour le partage communautaire';

  @override
  String get failedToUpdateSettings =>
      'Échec de la mise à jour des paramètres de partage';

  @override
  String get noPermissionToUpdate =>
      'Vous n\'avez pas la permission de mettre à jour cet outil';

  @override
  String get toolNotFound => 'Outil introuvable dans la base de données';

  @override
  String get networkError => 'Erreur réseau. Vérifiez votre connexion';

  @override
  String get removeFromCommunity => 'Retirer de la Communauté';

  @override
  String get removeFromCommunityConfirmation =>
      'Voulez-vous vraiment retirer cet outil du partage communautaire ? Les autres membres ne pourront plus l\'emprunter.';

  @override
  String get toolRemovedFromSharing => 'Outil retiré du partage communautaire';

  @override
  String get failedToRemoveFromCommunity =>
      'Échec du retrait de l\'outil de la communauté';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeSystem => 'Système par défaut';

  @override
  String get themeLight => 'Mode clair';

  @override
  String get themeDark => 'Mode sombre';

  @override
  String get personalizedAds => 'Publicités personnalisées';

  @override
  String get personalizedAdsSubtitle =>
      'Autoriser les publicités personnalisées sur mobile (désactiver pour des annonces non personnalisées)';

  @override
  String get appVersion => 'Version de l\'application';

  @override
  String get dangerZone => 'Compte et confidentialité';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountSubtitle =>
      'Supprimer définitivement votre compte, vos outils et votre profil communautaire';

  @override
  String get deleteAccountConfirmTitle =>
      'Supprimer le compte définitivement ?';

  @override
  String get deleteAccountConfirmBody =>
      'Cela supprimera définitivement tous vos outils, votre historique d\'emprunt et vos données de profil. Cette action est irréversible.';

  @override
  String get deleteAccountRequiresRecentLogin =>
      'Par sécurité, veuillez vous déconnecter, vous reconnecter et réessayer de supprimer votre compte.';

  @override
  String get accountDeletedSuccess => 'Votre compte a été supprimé.';

  @override
  String errorDeletingAccount(String error) {
    return 'Impossible de supprimer le compte : $error';
  }

  @override
  String get totalToolsCount => 'Total';

  @override
  String get borrowedCountLabel => 'Prêtés';

  @override
  String get dueSoonCountLabel => 'À rendre';

  @override
  String get overdueCountLabel => 'En retard';

  @override
  String get allToolsInShedTitle => 'Tous les outils sont bien rangés !';

  @override
  String get allToolsInShedSubtitle =>
      'Lorsque vous prêtez un outil, les échéances et raccourcis de contact apparaissent ici.';

  @override
  String get callBorrower => 'Appeler l\'emprunteur';

  @override
  String get smsBorrower => 'Envoyer un SMS';

  @override
  String get emailBorrower => 'Envoyer un e-mail';

  @override
  String overdueBannerMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count outils prêtés nécessitent votre attention (en retard ou à rendre sous 3 jours).',
      one:
          '1 outil prêté nécessite votre attention (en retard ou à rendre sous 3 jours).',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Tous';

  @override
  String get filterShared => 'Partagés';

  @override
  String get categoryLabel => 'Catégorie';

  @override
  String get selectCategoryOptional => 'Sélectionner une catégorie (optionnel)';

  @override
  String get catPowerTools => 'Outils électriques';

  @override
  String get catHandTools => 'Outils à main';

  @override
  String get catGarden => 'Jardin et extérieur';

  @override
  String get catMeasuring => 'Mesure et traçage';

  @override
  String get catPainting => 'Peinture et finition';

  @override
  String get catAutomotive => 'Automobile';

  @override
  String get catLadders => 'Échelles et échafaudages';

  @override
  String get catOther => 'Autre';

  @override
  String get condNew => 'Neuf';

  @override
  String get condExcellent => 'Excellent';

  @override
  String get condGood => 'Bon';

  @override
  String get condFair => 'Usagé';

  @override
  String get condNeedsService => 'Entretien requis';

  @override
  String get customBrandLabel => 'Marque personnalisée';

  @override
  String get locationHint => 'ex. Garage, Étagère B2';

  @override
  String get notesLabel => 'Notes';

  @override
  String get selectMaintenanceDate => 'Changer la date';

  @override
  String get borrowHistoryTitle => 'Historique des Emprunts';

  @override
  String get noBorrowHistoryYet =>
      'Aucun historique d\'emprunt enregistré pour le moment.';

  @override
  String borrowedPeriod(String borrowDate, String returnDate) {
    return 'Prêté : $borrowDate • Retourné : $returnDate';
  }

  @override
  String get rateTool => 'Évaluer l\'Outil';

  @override
  String rateToolTitle(String toolName) {
    return 'Évaluer $toolName';
  }

  @override
  String get yourRating => 'Votre Note';

  @override
  String get reviewCommentOptional => 'Commentaire (optionnel)';

  @override
  String get returnedOnTime => 'Retourné à temps';

  @override
  String get inGoodCondition => 'Outil en bon état';

  @override
  String get submitRating => 'Envoyer l\'Évaluation';

  @override
  String get ratingSubmittedSuccess =>
      'Merci ! Votre évaluation a été enregistrée.';

  @override
  String errorSubmittingRating(String error) {
    return 'Impossible d\'envoyer l\'évaluation : $error';
  }

  @override
  String get requestsTab => 'Demandes';

  @override
  String get incomingRequests => 'Reçues';

  @override
  String get outgoingRequests => 'Envoyées';

  @override
  String get noIncomingRequests => 'Aucune demande d\'emprunt reçue.';

  @override
  String get noOutgoingRequests =>
      'Vous n\'avez encore envoyé aucune demande d\'emprunt.';

  @override
  String requestedBy(String name) {
    return 'Demandé par : $name';
  }

  @override
  String requestDates(String startDate, String endDate) {
    return '$startDate – $endDate';
  }

  @override
  String get approve => 'Approuver';

  @override
  String get decline => 'Refuser';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusApproved => 'Approuvée';

  @override
  String get statusDeclined => 'Refusée';

  @override
  String get requestApprovedSuccess =>
      'Demande approuvée et outil marqué comme prêté !';

  @override
  String get requestDeclinedSuccess => 'Demande refusée.';
}
