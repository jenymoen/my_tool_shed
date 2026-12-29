// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Tool Shed';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get allTools => 'All Tools';

  @override
  String get community => 'Community';

  @override
  String get communityTitle => 'Community';

  @override
  String get profile => 'Profile';

  @override
  String get myProfile => 'My Profile';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get retry => 'Retry';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get submit => 'Submit';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get french => 'French';

  @override
  String get norwegian => 'Norwegian';

  @override
  String get login => 'Login';

  @override
  String get signUp => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get passwordResetEmailSent =>
      'Password reset email sent. Please check your inbox.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get enterValidEmail => 'Please enter a valid email address';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get googleSignInCancelled => 'Google sign-in was cancelled.';

  @override
  String get borrowTool => 'Borrow Tool';

  @override
  String get returnTool => 'Return Tool';

  @override
  String get selectToolToBorrow => 'Select Tool to Borrow';

  @override
  String get borrowerName => 'Borrower Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get startDate => 'Start Date';

  @override
  String get returnDate => 'Return Date';

  @override
  String get endDate => 'End Date';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectStartDate => 'Select start date';

  @override
  String get selectReturnDate => 'Select return date';

  @override
  String get enterBorrowerManually => 'Enter borrower manually';

  @override
  String get chooseCommunityMember => 'Choose a community member';

  @override
  String get enterBorrowerName => 'Enter borrower\'s name';

  @override
  String get enterBorrowerPhone => 'Enter borrower\'s phone';

  @override
  String get enterBorrowerEmail => 'Enter borrower\'s email';

  @override
  String get borrowNotes => 'Borrow Notes';

  @override
  String get returnNotes => 'Return Notes';

  @override
  String get addBorrowNotes => 'Add notes about the borrow';

  @override
  String get addReturnNotes => 'Add notes about the return';

  @override
  String get viewBorrowHistory => 'View Borrow History';

  @override
  String get markAsBorrowed => 'Mark as Borrowed';

  @override
  String get markAsReturned => 'Mark as Returned';

  @override
  String get noToolsYet => 'No tools yet. Add some!';

  @override
  String get noToolsAvailable => 'No tools are currently borrowed out.';

  @override
  String get allToolsBorrowedOrEmpty =>
      'All your tools are currently borrowed out, or you have not added any tools yet.';

  @override
  String get overdue => 'Overdue';

  @override
  String get dueSoon => 'Due Soon';

  @override
  String get otherBorrowedItems => 'Other Borrowed Items';

  @override
  String get borrowed => 'Borrowed';

  @override
  String get available => 'Available';

  @override
  String days(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String overdueBy(String days) {
    return 'Overdue by $days';
  }

  @override
  String dueIn(String days) {
    return 'Due: $days';
  }

  @override
  String brand(String brand) {
    return 'Brand: $brand';
  }

  @override
  String categoryValue(String category) {
    return 'Category: $category';
  }

  @override
  String borrowedBy(String name) {
    return 'Borrowed by: $name';
  }

  @override
  String returnBy(String date) {
    return 'Return by: $date';
  }

  @override
  String toolLentSuccess(String toolName, String borrowerName) {
    return '\"$toolName\" lent to $borrowerName.';
  }

  @override
  String toolReturnedSuccess(String toolName) {
    return '\"$toolName\" marked as returned.';
  }

  @override
  String errorLoadingTools(String error) {
    return 'Error loading tools: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Error loading data: $error';
  }

  @override
  String errorBorrowingTool(String error) {
    return 'Error borrowing tool: $error';
  }

  @override
  String errorReturningTool(String error) {
    return 'Error returning tool: $error';
  }

  @override
  String get addNewTool => 'Add New Tool';

  @override
  String get addTool => 'Add Tool';

  @override
  String get editTool => 'Edit Tool';

  @override
  String editToolTitle(String toolName) {
    return 'Edit $toolName';
  }

  @override
  String get deleteTool => 'Delete Tool';

  @override
  String deleteToolConfirmation(String toolName) {
    return 'Are you sure you want to delete \"$toolName\"? This will also delete its borrow history and remove it from community sharing.';
  }

  @override
  String get toolName => 'Tool Name';

  @override
  String get enterToolName => 'Enter tool name';

  @override
  String get pleaseEnterToolName => 'Please enter a tool name';

  @override
  String get brandLabel => 'Brand';

  @override
  String get selectBrandOptional => 'Select brand (optional)';

  @override
  String get selectImage => 'Select Image';

  @override
  String get changeImage => 'Change Image';

  @override
  String get takePicture => 'Take Picture';

  @override
  String get takeNewPicture => 'Take New Picture';

  @override
  String toolAddedSuccess(String toolName) {
    return '\"$toolName\" added successfully.';
  }

  @override
  String toolUpdatedSuccess(String toolName) {
    return '\"$toolName\" updated successfully.';
  }

  @override
  String toolDeletedSuccess(String toolName) {
    return '\"$toolName\" deleted successfully.';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'Could not select image: $error';
  }

  @override
  String failedToUploadImage(String error) {
    return 'Failed to upload image: $error';
  }

  @override
  String failedToAddTool(String error) {
    return 'Failed to add tool: $error';
  }

  @override
  String failedToUpdateTool(String error) {
    return 'Failed to update tool: $error';
  }

  @override
  String failedToDeleteTool(String error) {
    return 'Failed to delete tool: $error';
  }

  @override
  String get fullName => 'Full Name';

  @override
  String get pleaseEnterFullName => 'Please enter your full name';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get profileUpdatedSuccess => 'Profile updated successfully!';

  @override
  String errorUpdatingProfile(String error) {
    return 'Error updating profile: $error';
  }

  @override
  String emailValue(String email) {
    return 'Email: $email';
  }

  @override
  String get notAvailable => 'Not available';

  @override
  String get noEmailAvailable => 'No email available';

  @override
  String get noEmailProvided => 'No email provided';

  @override
  String get defaultUser => 'User';

  @override
  String get members => 'Members';

  @override
  String get tools => 'Tools';

  @override
  String get trustNetwork => 'Trust Network';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get searchTools => 'Search tools...';

  @override
  String get sortTools => 'Sort tools';

  @override
  String get sortByRating => 'Sort by Rating';

  @override
  String get sortByName => 'Sort by Name';

  @override
  String get sortByBrand => 'Sort by Brand';

  @override
  String get noToolsFound => 'No tools found';

  @override
  String get tryAdjustingSearchOrFilters =>
      'Try adjusting your search or filters';

  @override
  String get searchMembers => 'Search members...';

  @override
  String get searchCommunityMembers => 'Search community members...';

  @override
  String get noMembersFound => 'No members found';

  @override
  String get noMembersMatchSearch => 'No members match your search';

  @override
  String get addTrustedMember => 'Add Trusted Member';

  @override
  String get addMember => 'Add Member';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get editMyProfile => 'Edit My Profile';

  @override
  String get name => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get bio => 'Bio';

  @override
  String get about => 'About';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get enterYourPhone => 'Enter your phone number';

  @override
  String get enterYourAddress => 'Enter your address';

  @override
  String get tellUsAboutYourself => 'Tell us about yourself';

  @override
  String memberAddedToTrust(String memberName) {
    return '$memberName added to your trust network';
  }

  @override
  String get memberRemovedFromTrust => 'Member removed from trusted network';

  @override
  String get addToTrustNetwork => 'Add to trusted network';

  @override
  String get removeFromTrustNetwork => 'Remove from trusted network';

  @override
  String errorUpdatingTrust(String error) {
    return 'Error updating trust status: $error';
  }

  @override
  String trustedByCount(int count) {
    return 'Trusted by $count members';
  }

  @override
  String trustNetworkSummary(int trustedByCount, int trustsCount) {
    return 'Trusted by $trustedByCount members • Trusts $trustsCount members';
  }

  @override
  String get availableTools => 'Available Tools';

  @override
  String get noToolsAvailableForBorrowing => 'No tools available for borrowing';

  @override
  String get trustedMembersTab => 'Trusted Members';

  @override
  String get trustedByTab => 'Trusted By';

  @override
  String get noTrustedMembers => 'You haven\'t trusted any members yet';

  @override
  String get noMembersTrustYou => 'No members trust you yet';

  @override
  String get noRecommendedToolsYet => 'No recommended tools yet';

  @override
  String get recommendedToolsHint =>
      'Tools will appear here as you build trust with other community members';

  @override
  String ratingsCount(int count) {
    return '($count ratings)';
  }

  @override
  String ratingValue(String rating) {
    return 'Rating: $rating';
  }

  @override
  String get owner => 'Owner';

  @override
  String get location => 'Location';

  @override
  String get condition => 'Condition';

  @override
  String get lastMaintenance => 'Last Maintenance';

  @override
  String get maintenanceNotes => 'Maintenance Notes';

  @override
  String get availableForCommunity => 'Available for Community';

  @override
  String get currentlyBorrowedOut => 'Currently Borrowed Out';

  @override
  String get borrowRequestsRequireApproval =>
      'Borrow requests require approval';

  @override
  String get openForImmediateBorrowing => 'Open for immediate borrowing';

  @override
  String get ratingsAndReviews => 'Ratings & Reviews';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String ratedByOn(String raterName, String date) {
    return 'By $raterName on $date';
  }

  @override
  String get requestToBorrow => 'Request to Borrow';

  @override
  String requestToBorrowTitle(String toolName) {
    return 'Request to Borrow $toolName';
  }

  @override
  String get notesOptional => 'Notes (Optional)';

  @override
  String get borrowRequestNotesHint =>
      'Add any additional information about your request';

  @override
  String get submitRequest => 'Submit Request';

  @override
  String get borrowRequestSubmitted => 'Borrow request submitted';

  @override
  String failedToSubmitBorrowRequest(String error) {
    return 'Failed to submit borrow request: $error';
  }

  @override
  String get communitySharingSettings => 'Community Sharing Settings';

  @override
  String get requireApproval => 'Require Approval';

  @override
  String get requireApprovalDescription =>
      'Approve each borrow request before allowing the tool to be borrowed';

  @override
  String get allowedBorrowers => 'Allowed Borrowers';

  @override
  String get allCommunityMembersCanBorrow =>
      'All community members can borrow this tool';

  @override
  String get addAllowedBorrowers => 'Add Allowed Borrowers';

  @override
  String get addBorrower => 'Add Borrower';

  @override
  String get makeAvailable => 'Make Available';

  @override
  String get stopSharing => 'Stop Sharing';

  @override
  String get toolAvailableForCommunity =>
      'Tool is now available for community sharing';

  @override
  String get failedToUpdateSettings => 'Failed to update sharing settings';

  @override
  String get noPermissionToUpdate =>
      'You do not have permission to update this tool';

  @override
  String get toolNotFound => 'Tool not found in database';

  @override
  String get networkError => 'Network error. Please check your connection';

  @override
  String get removeFromCommunity => 'Remove from Community';

  @override
  String get removeFromCommunityConfirmation =>
      'Are you sure you want to remove this tool from community sharing? This will prevent other members from borrowing it.';

  @override
  String get toolRemovedFromSharing => 'Tool removed from community sharing';

  @override
  String get failedToRemoveFromCommunity =>
      'Failed to remove tool from community';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light mode';

  @override
  String get themeDark => 'Dark mode';

  @override
  String get personalizedAds => 'Personalized Ads';

  @override
  String get personalizedAdsSubtitle =>
      'Allow personalized ads on mobile (turn off for non-personalized ads)';

  @override
  String get appVersion => 'App Version';

  @override
  String get dangerZone => 'Account & Privacy';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently delete your account, tools, and community profile';

  @override
  String get deleteAccountConfirmTitle => 'Delete Account Permanently?';

  @override
  String get deleteAccountConfirmBody =>
      'This will permanently delete all your tools, borrow history, and profile data. This action cannot be undone.';

  @override
  String get deleteAccountRequiresRecentLogin =>
      'For security reasons, please log out, log back in, and try deleting your account again.';

  @override
  String get accountDeletedSuccess => 'Your account has been deleted.';

  @override
  String errorDeletingAccount(String error) {
    return 'Could not delete account: $error';
  }

  @override
  String get totalToolsCount => 'Total';

  @override
  String get borrowedCountLabel => 'Borrowed';

  @override
  String get dueSoonCountLabel => 'Due Soon';

  @override
  String get overdueCountLabel => 'Overdue';

  @override
  String get allToolsInShedTitle => 'All tools are safely in the shed!';

  @override
  String get allToolsInShedSubtitle =>
      'When you lend out a tool, due dates and borrower contact shortcuts will appear here.';

  @override
  String get callBorrower => 'Call borrower';

  @override
  String get smsBorrower => 'Send SMS';

  @override
  String get emailBorrower => 'Send email';

  @override
  String overdueBannerMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count borrowed tools need attention (overdue or due within 3 days).',
      one: '1 borrowed tool needs attention (overdue or due within 3 days).',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterShared => 'Shared';

  @override
  String get categoryLabel => 'Category';

  @override
  String get selectCategoryOptional => 'Select category (optional)';

  @override
  String get catPowerTools => 'Power Tools';

  @override
  String get catHandTools => 'Hand Tools';

  @override
  String get catGarden => 'Garden & Outdoor';

  @override
  String get catMeasuring => 'Measuring & Layout';

  @override
  String get catPainting => 'Painting & Finishing';

  @override
  String get catAutomotive => 'Automotive';

  @override
  String get catLadders => 'Ladders & Access';

  @override
  String get catOther => 'Other';

  @override
  String get condNew => 'New';

  @override
  String get condExcellent => 'Excellent';

  @override
  String get condGood => 'Good';

  @override
  String get condFair => 'Used / Fair';

  @override
  String get condNeedsService => 'Needs Maintenance';

  @override
  String get customBrandLabel => 'Custom brand name';

  @override
  String get locationHint => 'e.g. Garage, Shelf B2';

  @override
  String get notesLabel => 'Notes';

  @override
  String get selectMaintenanceDate => 'Change Date';

  @override
  String get borrowHistoryTitle => 'Borrow History';

  @override
  String get noBorrowHistoryYet => 'No borrow history recorded yet.';

  @override
  String borrowedPeriod(String borrowDate, String returnDate) {
    return 'Borrowed: $borrowDate • Returned: $returnDate';
  }

  @override
  String get rateTool => 'Rate Tool';

  @override
  String rateToolTitle(String toolName) {
    return 'Rate $toolName';
  }

  @override
  String get yourRating => 'Your Rating';

  @override
  String get reviewCommentOptional => 'Comment (optional)';

  @override
  String get returnedOnTime => 'Returned on time';

  @override
  String get inGoodCondition => 'Tool in good condition';

  @override
  String get submitRating => 'Submit Rating';

  @override
  String get ratingSubmittedSuccess => 'Thank you! Your rating has been saved.';

  @override
  String errorSubmittingRating(String error) {
    return 'Could not submit rating: $error';
  }

  @override
  String get requestsTab => 'Requests';

  @override
  String get incomingRequests => 'Incoming';

  @override
  String get outgoingRequests => 'Sent';

  @override
  String get noIncomingRequests => 'No incoming borrow requests.';

  @override
  String get noOutgoingRequests => 'You haven\'t sent any borrow requests yet.';

  @override
  String requestedBy(String name) {
    return 'Requested by: $name';
  }

  @override
  String requestDates(String startDate, String endDate) {
    return '$startDate – $endDate';
  }

  @override
  String get approve => 'Approve';

  @override
  String get decline => 'Decline';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get requestApprovedSuccess =>
      'Request approved and tool marked as borrowed!';

  @override
  String get requestDeclinedSuccess => 'Request declined.';
}
