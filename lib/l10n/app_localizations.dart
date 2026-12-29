import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_nb.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('nb')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tool Shed'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @allTools.
  ///
  /// In en, this message translates to:
  /// **'All Tools'**
  String get allTools;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @communityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get french;

  /// No description provided for @norwegian.
  ///
  /// In en, this message translates to:
  /// **'Norwegian'**
  String get norwegian;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Please check your inbox.'**
  String get passwordResetEmailSent;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get enterValidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get googleSignInCancelled;

  /// No description provided for @borrowTool.
  ///
  /// In en, this message translates to:
  /// **'Borrow Tool'**
  String get borrowTool;

  /// No description provided for @returnTool.
  ///
  /// In en, this message translates to:
  /// **'Return Tool'**
  String get returnTool;

  /// No description provided for @selectToolToBorrow.
  ///
  /// In en, this message translates to:
  /// **'Select Tool to Borrow'**
  String get selectToolToBorrow;

  /// No description provided for @borrowerName.
  ///
  /// In en, this message translates to:
  /// **'Borrower Name'**
  String get borrowerName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @returnDate.
  ///
  /// In en, this message translates to:
  /// **'Return Date'**
  String get returnDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select start date'**
  String get selectStartDate;

  /// No description provided for @selectReturnDate.
  ///
  /// In en, this message translates to:
  /// **'Select return date'**
  String get selectReturnDate;

  /// No description provided for @enterBorrowerManually.
  ///
  /// In en, this message translates to:
  /// **'Enter borrower manually'**
  String get enterBorrowerManually;

  /// No description provided for @chooseCommunityMember.
  ///
  /// In en, this message translates to:
  /// **'Choose a community member'**
  String get chooseCommunityMember;

  /// No description provided for @enterBorrowerName.
  ///
  /// In en, this message translates to:
  /// **'Enter borrower\'s name'**
  String get enterBorrowerName;

  /// No description provided for @enterBorrowerPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter borrower\'s phone'**
  String get enterBorrowerPhone;

  /// No description provided for @enterBorrowerEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter borrower\'s email'**
  String get enterBorrowerEmail;

  /// No description provided for @borrowNotes.
  ///
  /// In en, this message translates to:
  /// **'Borrow Notes'**
  String get borrowNotes;

  /// No description provided for @returnNotes.
  ///
  /// In en, this message translates to:
  /// **'Return Notes'**
  String get returnNotes;

  /// No description provided for @addBorrowNotes.
  ///
  /// In en, this message translates to:
  /// **'Add notes about the borrow'**
  String get addBorrowNotes;

  /// No description provided for @addReturnNotes.
  ///
  /// In en, this message translates to:
  /// **'Add notes about the return'**
  String get addReturnNotes;

  /// No description provided for @viewBorrowHistory.
  ///
  /// In en, this message translates to:
  /// **'View Borrow History'**
  String get viewBorrowHistory;

  /// No description provided for @markAsBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Mark as Borrowed'**
  String get markAsBorrowed;

  /// No description provided for @markAsReturned.
  ///
  /// In en, this message translates to:
  /// **'Mark as Returned'**
  String get markAsReturned;

  /// No description provided for @noToolsYet.
  ///
  /// In en, this message translates to:
  /// **'No tools yet. Add some!'**
  String get noToolsYet;

  /// No description provided for @noToolsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No tools are currently borrowed out.'**
  String get noToolsAvailable;

  /// No description provided for @allToolsBorrowedOrEmpty.
  ///
  /// In en, this message translates to:
  /// **'All your tools are currently borrowed out, or you have not added any tools yet.'**
  String get allToolsBorrowedOrEmpty;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @dueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due Soon'**
  String get dueSoon;

  /// No description provided for @otherBorrowedItems.
  ///
  /// In en, this message translates to:
  /// **'Other Borrowed Items'**
  String get otherBorrowedItems;

  /// No description provided for @borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get borrowed;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{1 day} other{{count} days}}'**
  String days(num count);

  /// No description provided for @overdueBy.
  ///
  /// In en, this message translates to:
  /// **'Overdue by {days}'**
  String overdueBy(String days);

  /// No description provided for @dueIn.
  ///
  /// In en, this message translates to:
  /// **'Due: {days}'**
  String dueIn(String days);

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand: {brand}'**
  String brand(String brand);

  /// No description provided for @categoryValue.
  ///
  /// In en, this message translates to:
  /// **'Category: {category}'**
  String categoryValue(String category);

  /// No description provided for @borrowedBy.
  ///
  /// In en, this message translates to:
  /// **'Borrowed by: {name}'**
  String borrowedBy(String name);

  /// No description provided for @returnBy.
  ///
  /// In en, this message translates to:
  /// **'Return by: {date}'**
  String returnBy(String date);

  /// No description provided for @toolLentSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{toolName}\" lent to {borrowerName}.'**
  String toolLentSuccess(String toolName, String borrowerName);

  /// No description provided for @toolReturnedSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{toolName}\" marked as returned.'**
  String toolReturnedSuccess(String toolName);

  /// No description provided for @errorLoadingTools.
  ///
  /// In en, this message translates to:
  /// **'Error loading tools: {error}'**
  String errorLoadingTools(String error);

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data: {error}'**
  String errorLoadingData(String error);

  /// No description provided for @errorBorrowingTool.
  ///
  /// In en, this message translates to:
  /// **'Error borrowing tool: {error}'**
  String errorBorrowingTool(String error);

  /// No description provided for @errorReturningTool.
  ///
  /// In en, this message translates to:
  /// **'Error returning tool: {error}'**
  String errorReturningTool(String error);

  /// No description provided for @addNewTool.
  ///
  /// In en, this message translates to:
  /// **'Add New Tool'**
  String get addNewTool;

  /// No description provided for @addTool.
  ///
  /// In en, this message translates to:
  /// **'Add Tool'**
  String get addTool;

  /// No description provided for @editTool.
  ///
  /// In en, this message translates to:
  /// **'Edit Tool'**
  String get editTool;

  /// No description provided for @editToolTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {toolName}'**
  String editToolTitle(String toolName);

  /// No description provided for @deleteTool.
  ///
  /// In en, this message translates to:
  /// **'Delete Tool'**
  String get deleteTool;

  /// No description provided for @deleteToolConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{toolName}\"? This will also delete its borrow history and remove it from community sharing.'**
  String deleteToolConfirmation(String toolName);

  /// No description provided for @toolName.
  ///
  /// In en, this message translates to:
  /// **'Tool Name'**
  String get toolName;

  /// No description provided for @enterToolName.
  ///
  /// In en, this message translates to:
  /// **'Enter tool name'**
  String get enterToolName;

  /// No description provided for @pleaseEnterToolName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a tool name'**
  String get pleaseEnterToolName;

  /// No description provided for @brandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brandLabel;

  /// No description provided for @selectBrandOptional.
  ///
  /// In en, this message translates to:
  /// **'Select brand (optional)'**
  String get selectBrandOptional;

  /// No description provided for @selectImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @takePicture.
  ///
  /// In en, this message translates to:
  /// **'Take Picture'**
  String get takePicture;

  /// No description provided for @takeNewPicture.
  ///
  /// In en, this message translates to:
  /// **'Take New Picture'**
  String get takeNewPicture;

  /// No description provided for @toolAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{toolName}\" added successfully.'**
  String toolAddedSuccess(String toolName);

  /// No description provided for @toolUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{toolName}\" updated successfully.'**
  String toolUpdatedSuccess(String toolName);

  /// No description provided for @toolDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{toolName}\" deleted successfully.'**
  String toolDeletedSuccess(String toolName);

  /// No description provided for @couldNotSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Could not select image: {error}'**
  String couldNotSelectImage(String error);

  /// No description provided for @failedToUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image: {error}'**
  String failedToUploadImage(String error);

  /// No description provided for @failedToAddTool.
  ///
  /// In en, this message translates to:
  /// **'Failed to add tool: {error}'**
  String failedToAddTool(String error);

  /// No description provided for @failedToUpdateTool.
  ///
  /// In en, this message translates to:
  /// **'Failed to update tool: {error}'**
  String failedToUpdateTool(String error);

  /// No description provided for @failedToDeleteTool.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete tool: {error}'**
  String failedToDeleteTool(String error);

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get pleaseEnterFullName;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save Profile'**
  String get saveProfile;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccess;

  /// No description provided for @errorUpdatingProfile.
  ///
  /// In en, this message translates to:
  /// **'Error updating profile: {error}'**
  String errorUpdatingProfile(String error);

  /// No description provided for @emailValue.
  ///
  /// In en, this message translates to:
  /// **'Email: {email}'**
  String emailValue(String email);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @noEmailAvailable.
  ///
  /// In en, this message translates to:
  /// **'No email available'**
  String get noEmailAvailable;

  /// No description provided for @noEmailProvided.
  ///
  /// In en, this message translates to:
  /// **'No email provided'**
  String get noEmailProvided;

  /// No description provided for @defaultUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultUser;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @trustNetwork.
  ///
  /// In en, this message translates to:
  /// **'Trust Network'**
  String get trustNetwork;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @searchTools.
  ///
  /// In en, this message translates to:
  /// **'Search tools...'**
  String get searchTools;

  /// No description provided for @sortTools.
  ///
  /// In en, this message translates to:
  /// **'Sort tools'**
  String get sortTools;

  /// No description provided for @sortByRating.
  ///
  /// In en, this message translates to:
  /// **'Sort by Rating'**
  String get sortByRating;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Sort by Name'**
  String get sortByName;

  /// No description provided for @sortByBrand.
  ///
  /// In en, this message translates to:
  /// **'Sort by Brand'**
  String get sortByBrand;

  /// No description provided for @noToolsFound.
  ///
  /// In en, this message translates to:
  /// **'No tools found'**
  String get noToolsFound;

  /// No description provided for @tryAdjustingSearchOrFilters.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filters'**
  String get tryAdjustingSearchOrFilters;

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members...'**
  String get searchMembers;

  /// No description provided for @searchCommunityMembers.
  ///
  /// In en, this message translates to:
  /// **'Search community members...'**
  String get searchCommunityMembers;

  /// No description provided for @noMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get noMembersFound;

  /// No description provided for @noMembersMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No members match your search'**
  String get noMembersMatchSearch;

  /// No description provided for @addTrustedMember.
  ///
  /// In en, this message translates to:
  /// **'Add Trusted Member'**
  String get addTrustedMember;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMember;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @editMyProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit My Profile'**
  String get editMyProfile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterYourPhone;

  /// No description provided for @enterYourAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get enterYourAddress;

  /// No description provided for @tellUsAboutYourself.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get tellUsAboutYourself;

  /// No description provided for @memberAddedToTrust.
  ///
  /// In en, this message translates to:
  /// **'{memberName} added to your trust network'**
  String memberAddedToTrust(String memberName);

  /// No description provided for @memberRemovedFromTrust.
  ///
  /// In en, this message translates to:
  /// **'Member removed from trusted network'**
  String get memberRemovedFromTrust;

  /// No description provided for @addToTrustNetwork.
  ///
  /// In en, this message translates to:
  /// **'Add to trusted network'**
  String get addToTrustNetwork;

  /// No description provided for @removeFromTrustNetwork.
  ///
  /// In en, this message translates to:
  /// **'Remove from trusted network'**
  String get removeFromTrustNetwork;

  /// No description provided for @errorUpdatingTrust.
  ///
  /// In en, this message translates to:
  /// **'Error updating trust status: {error}'**
  String errorUpdatingTrust(String error);

  /// No description provided for @trustedByCount.
  ///
  /// In en, this message translates to:
  /// **'Trusted by {count} members'**
  String trustedByCount(int count);

  /// No description provided for @trustNetworkSummary.
  ///
  /// In en, this message translates to:
  /// **'Trusted by {trustedByCount} members • Trusts {trustsCount} members'**
  String trustNetworkSummary(int trustedByCount, int trustsCount);

  /// No description provided for @availableTools.
  ///
  /// In en, this message translates to:
  /// **'Available Tools'**
  String get availableTools;

  /// No description provided for @noToolsAvailableForBorrowing.
  ///
  /// In en, this message translates to:
  /// **'No tools available for borrowing'**
  String get noToolsAvailableForBorrowing;

  /// No description provided for @trustedMembersTab.
  ///
  /// In en, this message translates to:
  /// **'Trusted Members'**
  String get trustedMembersTab;

  /// No description provided for @trustedByTab.
  ///
  /// In en, this message translates to:
  /// **'Trusted By'**
  String get trustedByTab;

  /// No description provided for @noTrustedMembers.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t trusted any members yet'**
  String get noTrustedMembers;

  /// No description provided for @noMembersTrustYou.
  ///
  /// In en, this message translates to:
  /// **'No members trust you yet'**
  String get noMembersTrustYou;

  /// No description provided for @noRecommendedToolsYet.
  ///
  /// In en, this message translates to:
  /// **'No recommended tools yet'**
  String get noRecommendedToolsYet;

  /// No description provided for @recommendedToolsHint.
  ///
  /// In en, this message translates to:
  /// **'Tools will appear here as you build trust with other community members'**
  String get recommendedToolsHint;

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'({count} ratings)'**
  String ratingsCount(int count);

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating}'**
  String ratingValue(String rating);

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @lastMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Last Maintenance'**
  String get lastMaintenance;

  /// No description provided for @maintenanceNotes.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Notes'**
  String get maintenanceNotes;

  /// No description provided for @availableForCommunity.
  ///
  /// In en, this message translates to:
  /// **'Available for Community'**
  String get availableForCommunity;

  /// No description provided for @currentlyBorrowedOut.
  ///
  /// In en, this message translates to:
  /// **'Currently Borrowed Out'**
  String get currentlyBorrowedOut;

  /// No description provided for @borrowRequestsRequireApproval.
  ///
  /// In en, this message translates to:
  /// **'Borrow requests require approval'**
  String get borrowRequestsRequireApproval;

  /// No description provided for @openForImmediateBorrowing.
  ///
  /// In en, this message translates to:
  /// **'Open for immediate borrowing'**
  String get openForImmediateBorrowing;

  /// No description provided for @ratingsAndReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsAndReviews;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @ratedByOn.
  ///
  /// In en, this message translates to:
  /// **'By {raterName} on {date}'**
  String ratedByOn(String raterName, String date);

  /// No description provided for @requestToBorrow.
  ///
  /// In en, this message translates to:
  /// **'Request to Borrow'**
  String get requestToBorrow;

  /// No description provided for @requestToBorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Request to Borrow {toolName}'**
  String requestToBorrowTitle(String toolName);

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notesOptional;

  /// No description provided for @borrowRequestNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add any additional information about your request'**
  String get borrowRequestNotesHint;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @borrowRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Borrow request submitted'**
  String get borrowRequestSubmitted;

  /// No description provided for @failedToSubmitBorrowRequest.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit borrow request: {error}'**
  String failedToSubmitBorrowRequest(String error);

  /// No description provided for @communitySharingSettings.
  ///
  /// In en, this message translates to:
  /// **'Community Sharing Settings'**
  String get communitySharingSettings;

  /// No description provided for @requireApproval.
  ///
  /// In en, this message translates to:
  /// **'Require Approval'**
  String get requireApproval;

  /// No description provided for @requireApprovalDescription.
  ///
  /// In en, this message translates to:
  /// **'Approve each borrow request before allowing the tool to be borrowed'**
  String get requireApprovalDescription;

  /// No description provided for @allowedBorrowers.
  ///
  /// In en, this message translates to:
  /// **'Allowed Borrowers'**
  String get allowedBorrowers;

  /// No description provided for @allCommunityMembersCanBorrow.
  ///
  /// In en, this message translates to:
  /// **'All community members can borrow this tool'**
  String get allCommunityMembersCanBorrow;

  /// No description provided for @addAllowedBorrowers.
  ///
  /// In en, this message translates to:
  /// **'Add Allowed Borrowers'**
  String get addAllowedBorrowers;

  /// No description provided for @addBorrower.
  ///
  /// In en, this message translates to:
  /// **'Add Borrower'**
  String get addBorrower;

  /// No description provided for @makeAvailable.
  ///
  /// In en, this message translates to:
  /// **'Make Available'**
  String get makeAvailable;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get stopSharing;

  /// No description provided for @toolAvailableForCommunity.
  ///
  /// In en, this message translates to:
  /// **'Tool is now available for community sharing'**
  String get toolAvailableForCommunity;

  /// No description provided for @failedToUpdateSettings.
  ///
  /// In en, this message translates to:
  /// **'Failed to update sharing settings'**
  String get failedToUpdateSettings;

  /// No description provided for @noPermissionToUpdate.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to update this tool'**
  String get noPermissionToUpdate;

  /// No description provided for @toolNotFound.
  ///
  /// In en, this message translates to:
  /// **'Tool not found in database'**
  String get toolNotFound;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection'**
  String get networkError;

  /// No description provided for @removeFromCommunity.
  ///
  /// In en, this message translates to:
  /// **'Remove from Community'**
  String get removeFromCommunity;

  /// No description provided for @removeFromCommunityConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this tool from community sharing? This will prevent other members from borrowing it.'**
  String get removeFromCommunityConfirmation;

  /// No description provided for @toolRemovedFromSharing.
  ///
  /// In en, this message translates to:
  /// **'Tool removed from community sharing'**
  String get toolRemovedFromSharing;

  /// No description provided for @failedToRemoveFromCommunity.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove tool from community'**
  String get failedToRemoveFromCommunity;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get themeDark;

  /// No description provided for @personalizedAds.
  ///
  /// In en, this message translates to:
  /// **'Personalized Ads'**
  String get personalizedAds;

  /// No description provided for @personalizedAdsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow personalized ads on mobile (turn off for non-personalized ads)'**
  String get personalizedAdsSubtitle;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Account & Privacy'**
  String get dangerZone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account, tools, and community profile'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account Permanently?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all your tools, borrow history, and profile data. This action cannot be undone.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, please log out, log back in, and try deleting your account again.'**
  String get deleteAccountRequiresRecentLogin;

  /// No description provided for @accountDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeletedSuccess;

  /// No description provided for @errorDeletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account: {error}'**
  String errorDeletingAccount(String error);

  /// No description provided for @totalToolsCount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalToolsCount;

  /// No description provided for @borrowedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get borrowedCountLabel;

  /// No description provided for @dueSoonCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Soon'**
  String get dueSoonCountLabel;

  /// No description provided for @overdueCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueCountLabel;

  /// No description provided for @allToolsInShedTitle.
  ///
  /// In en, this message translates to:
  /// **'All tools are safely in the shed!'**
  String get allToolsInShedTitle;

  /// No description provided for @allToolsInShedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you lend out a tool, due dates and borrower contact shortcuts will appear here.'**
  String get allToolsInShedSubtitle;

  /// No description provided for @callBorrower.
  ///
  /// In en, this message translates to:
  /// **'Call borrower'**
  String get callBorrower;

  /// No description provided for @smsBorrower.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get smsBorrower;

  /// No description provided for @emailBorrower.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get emailBorrower;

  /// No description provided for @overdueBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 borrowed tool needs attention (overdue or due within 3 days).} other{{count} borrowed tools need attention (overdue or due within 3 days).}}'**
  String overdueBannerMessage(num count);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get filterShared;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @selectCategoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Select category (optional)'**
  String get selectCategoryOptional;

  /// No description provided for @catPowerTools.
  ///
  /// In en, this message translates to:
  /// **'Power Tools'**
  String get catPowerTools;

  /// No description provided for @catHandTools.
  ///
  /// In en, this message translates to:
  /// **'Hand Tools'**
  String get catHandTools;

  /// No description provided for @catGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden & Outdoor'**
  String get catGarden;

  /// No description provided for @catMeasuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring & Layout'**
  String get catMeasuring;

  /// No description provided for @catPainting.
  ///
  /// In en, this message translates to:
  /// **'Painting & Finishing'**
  String get catPainting;

  /// No description provided for @catAutomotive.
  ///
  /// In en, this message translates to:
  /// **'Automotive'**
  String get catAutomotive;

  /// No description provided for @catLadders.
  ///
  /// In en, this message translates to:
  /// **'Ladders & Access'**
  String get catLadders;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @condNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get condNew;

  /// No description provided for @condExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get condExcellent;

  /// No description provided for @condGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get condGood;

  /// No description provided for @condFair.
  ///
  /// In en, this message translates to:
  /// **'Used / Fair'**
  String get condFair;

  /// No description provided for @condNeedsService.
  ///
  /// In en, this message translates to:
  /// **'Needs Maintenance'**
  String get condNeedsService;

  /// No description provided for @customBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom brand name'**
  String get customBrandLabel;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Garage, Shelf B2'**
  String get locationHint;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @selectMaintenanceDate.
  ///
  /// In en, this message translates to:
  /// **'Change Date'**
  String get selectMaintenanceDate;

  /// No description provided for @borrowHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Borrow History'**
  String get borrowHistoryTitle;

  /// No description provided for @noBorrowHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No borrow history recorded yet.'**
  String get noBorrowHistoryYet;

  /// No description provided for @borrowedPeriod.
  ///
  /// In en, this message translates to:
  /// **'Borrowed: {borrowDate} • Returned: {returnDate}'**
  String borrowedPeriod(String borrowDate, String returnDate);

  /// No description provided for @rateTool.
  ///
  /// In en, this message translates to:
  /// **'Rate Tool'**
  String get rateTool;

  /// No description provided for @rateToolTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {toolName}'**
  String rateToolTitle(String toolName);

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your Rating'**
  String get yourRating;

  /// No description provided for @reviewCommentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get reviewCommentOptional;

  /// No description provided for @returnedOnTime.
  ///
  /// In en, this message translates to:
  /// **'Returned on time'**
  String get returnedOnTime;

  /// No description provided for @inGoodCondition.
  ///
  /// In en, this message translates to:
  /// **'Tool in good condition'**
  String get inGoodCondition;

  /// No description provided for @submitRating.
  ///
  /// In en, this message translates to:
  /// **'Submit Rating'**
  String get submitRating;

  /// No description provided for @ratingSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your rating has been saved.'**
  String get ratingSubmittedSuccess;

  /// No description provided for @errorSubmittingRating.
  ///
  /// In en, this message translates to:
  /// **'Could not submit rating: {error}'**
  String errorSubmittingRating(String error);

  /// No description provided for @requestsTab.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsTab;

  /// No description provided for @incomingRequests.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incomingRequests;

  /// No description provided for @outgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get outgoingRequests;

  /// No description provided for @noIncomingRequests.
  ///
  /// In en, this message translates to:
  /// **'No incoming borrow requests.'**
  String get noIncomingRequests;

  /// No description provided for @noOutgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t sent any borrow requests yet.'**
  String get noOutgoingRequests;

  /// No description provided for @requestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by: {name}'**
  String requestedBy(String name);

  /// No description provided for @requestDates.
  ///
  /// In en, this message translates to:
  /// **'{startDate} – {endDate}'**
  String requestDates(String startDate, String endDate);

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @requestApprovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request approved and tool marked as borrowed!'**
  String get requestApprovedSuccess;

  /// No description provided for @requestDeclinedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request declined.'**
  String get requestDeclinedSuccess;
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
      <String>['en', 'es', 'fr', 'nb'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'nb':
      return AppLocalizationsNb();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
