import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_ar.dart';
import 'strings_bn.dart';
import 'strings_de.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_hi.dart';
import 'strings_id.dart';
import 'strings_pt.dart';
import 'strings_ru.dart';
import 'strings_ur.dart';
import 'strings_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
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
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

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
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('pt'),
    Locale('ru'),
    Locale('ur'),
    Locale('zh'),
  ];

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get discover;

  /// No description provided for @arena.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get arena;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYou;

  /// No description provided for @trending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trending;

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone is playing'**
  String get everyone;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @swipe.
  ///
  /// In en, this message translates to:
  /// **'Swipe up for the next game'**
  String get swipe;

  /// No description provided for @playNow.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get playNow;

  /// No description provided for @nextGame.
  ///
  /// In en, this message translates to:
  /// **'Next game'**
  String get nextGame;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @queue.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get queue;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save game'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get removeFavorite;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @shareGame.
  ///
  /// In en, this message translates to:
  /// **'Share game'**
  String get shareGame;

  /// No description provided for @challengeFriend.
  ///
  /// In en, this message translates to:
  /// **'Challenge a friend'**
  String get challengeFriend;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get more;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'Game details'**
  String get about;

  /// No description provided for @similar.
  ///
  /// In en, this message translates to:
  /// **'You might like'**
  String get similar;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate this game'**
  String get rate;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @best.
  ///
  /// In en, this message translates to:
  /// **'Your best'**
  String get best;

  /// No description provided for @highScore.
  ///
  /// In en, this message translates to:
  /// **'High score'**
  String get highScore;

  /// No description provided for @plays.
  ///
  /// In en, this message translates to:
  /// **'Plays'**
  String get plays;

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @world.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get world;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @myCountry.
  ///
  /// In en, this message translates to:
  /// **'My country'**
  String get myCountry;

  /// No description provided for @chooseCountry.
  ///
  /// In en, this message translates to:
  /// **'Add a country in your profile for local rankings.'**
  String get chooseCountry;

  /// No description provided for @emptyBoard.
  ///
  /// In en, this message translates to:
  /// **'No scores yet. Set the first record!'**
  String get emptyBoard;

  /// No description provided for @unverified.
  ///
  /// In en, this message translates to:
  /// **'Casual scores are unverified'**
  String get unverified;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Server-signed score'**
  String get verified;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Game of the week'**
  String get weekly;

  /// No description provided for @sprint.
  ///
  /// In en, this message translates to:
  /// **'Time attack'**
  String get sprint;

  /// No description provided for @friend.
  ///
  /// In en, this message translates to:
  /// **'Friend challenge'**
  String get friend;

  /// No description provided for @expiredInvite.
  ///
  /// In en, this message translates to:
  /// **'The challenge ended. Enjoy a regular round.'**
  String get expiredInvite;

  /// No description provided for @ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get minute;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get day;

  /// No description provided for @second.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get second;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get points;

  /// No description provided for @won.
  ///
  /// In en, this message translates to:
  /// **'Challenge won!'**
  String get won;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @roundOver.
  ///
  /// In en, this message translates to:
  /// **'Round complete'**
  String get roundOver;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Getting your game ready…'**
  String get loading;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving your score…'**
  String get saving;

  /// No description provided for @joinRounds.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your next rounds.'**
  String get joinRounds;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search games'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse games'**
  String get browse;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'No games here yet'**
  String get empty;

  /// No description provided for @emptySearch.
  ///
  /// In en, this message translates to:
  /// **'Try another name or category.'**
  String get emptySearch;

  /// No description provided for @emptyFavorites.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on a game to find it here.'**
  String get emptyFavorites;

  /// No description provided for @emptyArena.
  ///
  /// In en, this message translates to:
  /// **'More challenges are on the way.'**
  String get emptyArena;

  /// No description provided for @dailyPlayers.
  ///
  /// In en, this message translates to:
  /// **'Players today'**
  String get dailyPlayers;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @xp.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get xp;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get streak;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @exploreToEarn.
  ///
  /// In en, this message translates to:
  /// **'Discover new games and hit targets to unlock titles.'**
  String get exploreToEarn;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New to Playzo? Create an account'**
  String get newHere;

  /// No description provided for @returning.
  ///
  /// In en, this message translates to:
  /// **'Already a player? Sign in'**
  String get returning;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcome;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get join;

  /// No description provided for @joinHint.
  ///
  /// In en, this message translates to:
  /// **'Save favorites, earn XP and challenge your friends.'**
  String get joinHint;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest player'**
  String get guest;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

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

  /// No description provided for @countryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code, e.g. JO (optional)'**
  String get countryCode;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Use 8 to 72 characters'**
  String get invalidPassword;

  /// No description provided for @invalidCountry.
  ///
  /// In en, this message translates to:
  /// **'Use two letters, e.g. JO'**
  String get invalidCountry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get saved;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @interests.
  ///
  /// In en, this message translates to:
  /// **'Favorite categories'**
  String get interests;

  /// No description provided for @interestHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what you love to personalize your feed.'**
  String get interestHint;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Player title'**
  String get title;

  /// No description provided for @noTitle.
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get noTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkMode;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get recent;

  /// No description provided for @emptyRecent.
  ///
  /// In en, this message translates to:
  /// **'Play a round to see it here'**
  String get emptyRecent;

  /// No description provided for @originals.
  ///
  /// In en, this message translates to:
  /// **'Originals'**
  String get originals;

  /// No description provided for @previewRound.
  ///
  /// In en, this message translates to:
  /// **'Local preview. This round won’t be saved to your account.'**
  String get previewRound;

  /// No description provided for @mentoDescription.
  ///
  /// In en, this message translates to:
  /// **'A free game by Mentogames. Rate it after you play.'**
  String get mentoDescription;

  /// No description provided for @dailyQuest.
  ///
  /// In en, this message translates to:
  /// **'Daily triple'**
  String get dailyQuest;

  /// No description provided for @questGoal.
  ///
  /// In en, this message translates to:
  /// **'Reach the target in 3 different Originals today for 40 XP and 8 coins.'**
  String get questGoal;

  /// No description provided for @questDone.
  ///
  /// In en, this message translates to:
  /// **'Triple complete! You earned 40 XP and 8 coins.'**
  String get questDone;

  /// No description provided for @activityNotice.
  ///
  /// In en, this message translates to:
  /// **'For signed-in players we record games, session times and results for recommendations and insights. Guest play is available.'**
  String get activityNotice;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'When you sign in, we record games, session times, estimated play duration, scores, saves and preferences. Authorized admins review play history for analytics and recommendations. You can play as a guest without linking rounds to your account. Your name, title and scores may appear on rankings. Third-party games have their own policies. We never pass your account token to games. When you turn on notifications we use Firebase and store the app installation ID, language and platform for delivery. Signing out or unsubscribing disconnects this device.'**
  String get privacyBody;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @studio.
  ///
  /// In en, this message translates to:
  /// **'Creator studio'**
  String get studio;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit a game'**
  String get submit;

  /// No description provided for @submitHint.
  ///
  /// In en, this message translates to:
  /// **'Your submission is reviewed before it goes live.'**
  String get submitHint;

  /// No description provided for @editSubmission.
  ///
  /// In en, this message translates to:
  /// **'Edit submission'**
  String get editSubmission;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get review;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get pending;

  /// No description provided for @published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Needs changes'**
  String get rejected;

  /// No description provided for @gameName.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get gameName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @gameUrl.
  ///
  /// In en, this message translates to:
  /// **'HTTPS game URL'**
  String get gameUrl;

  /// No description provided for @previewUrl.
  ///
  /// In en, this message translates to:
  /// **'Video URL (optional)'**
  String get previewUrl;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @maxScore.
  ///
  /// In en, this message translates to:
  /// **'Score limit'**
  String get maxScore;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Choose cover'**
  String get image;

  /// No description provided for @imageHint.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG or WebP, up to 4 MB'**
  String get imageHint;

  /// No description provided for @signedMode.
  ///
  /// In en, this message translates to:
  /// **'Require server signature'**
  String get signedMode;

  /// No description provided for @signedHint.
  ///
  /// In en, this message translates to:
  /// **'Use only with a game server that signs scores.'**
  String get signedHint;

  /// No description provided for @earnings.
  ///
  /// In en, this message translates to:
  /// **'Estimated balance'**
  String get earnings;

  /// No description provided for @earnHint.
  ///
  /// In en, this message translates to:
  /// **'First signed round of 10+ seconds per player per day. Excludes your rounds. No automatic payouts.'**
  String get earnHint;

  /// No description provided for @qualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified player days'**
  String get qualified;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Play time'**
  String get duration;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Show signing key'**
  String get key;

  /// No description provided for @keyHint.
  ///
  /// In en, this message translates to:
  /// **'Private. Keep this key on your game server only.'**
  String get keyHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dismiss;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Connection unavailable. Check your network and try again.'**
  String get offline;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get server;

  /// No description provided for @invalid.
  ///
  /// In en, this message translates to:
  /// **'Check your details and try again.'**
  String get invalid;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @choosePrefix.
  ///
  /// In en, this message translates to:
  /// **'Choose a calling code'**
  String get choosePrefix;

  /// No description provided for @searchPrefix.
  ///
  /// In en, this message translates to:
  /// **'Country name or calling code'**
  String get searchPrefix;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @recover.
  ///
  /// In en, this message translates to:
  /// **'Recover your account'**
  String get recover;

  /// No description provided for @recoverHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email to request a code. Older accounts can add their phone number after verification.'**
  String get recoverHint;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get sendCode;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get enterCode;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to'**
  String get otpHint;

  /// No description provided for @resetHint.
  ///
  /// In en, this message translates to:
  /// **'If this address has an account, a code will be sent to'**
  String get resetHint;

  /// No description provided for @emailCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get emailCode;

  /// No description provided for @confirmCode.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get confirmCode;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resend;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @wrongConfirm.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get wrongConfirm;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with your phone.'**
  String get passwordChanged;

  /// No description provided for @linkPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number to your existing account. Your games and points stay with you.'**
  String get linkPhone;

  /// No description provided for @badPhone.
  ///
  /// In en, this message translates to:
  /// **'Check your phone number and country code.'**
  String get badPhone;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'This code is incorrect or expired.'**
  String get invalidCode;

  /// No description provided for @verificationExpired.
  ///
  /// In en, this message translates to:
  /// **'Verification expired. Request a new code.'**
  String get verificationExpired;

  /// No description provided for @registrationConflict.
  ///
  /// In en, this message translates to:
  /// **'Those details are already in use. Try signing in or recovering your account.'**
  String get registrationConflict;

  /// No description provided for @mailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not send the verification email. Please try again.'**
  String get mailUnavailable;

  /// No description provided for @credentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect phone number or password.'**
  String get credentials;

  /// No description provided for @otpLifetime.
  ///
  /// In en, this message translates to:
  /// **'Valid for 10 minutes'**
  String get otpLifetime;

  /// No description provided for @phoneSignup.
  ///
  /// In en, this message translates to:
  /// **'Sign in by phone. Your email verifies and recovers your account.'**
  String get phoneSignup;

  /// No description provided for @useOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get useOtherEmail;

  /// No description provided for @verifiedEmail.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get verifiedEmail;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue playing'**
  String get continueGame;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get expired;

  /// No description provided for @forbidden.
  ///
  /// In en, this message translates to:
  /// **'This action could not be authorized.'**
  String get forbidden;

  /// No description provided for @missing.
  ///
  /// In en, this message translates to:
  /// **'This content is no longer available.'**
  String get missing;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in a minute.'**
  String get limit;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Time ran out. Start a new round.'**
  String get timeout;

  /// No description provided for @conflict.
  ///
  /// In en, this message translates to:
  /// **'Already submitted or no longer editable.'**
  String get conflict;

  /// No description provided for @unsupported.
  ///
  /// In en, this message translates to:
  /// **'This game could not open here.'**
  String get unsupported;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Could not access secure storage.'**
  String get storage;

  /// No description provided for @rushHint.
  ///
  /// In en, this message translates to:
  /// **'Change lanes, collect crystals and dodge barriers.'**
  String get rushHint;

  /// No description provided for @prismHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the numbers from lowest to highest before time runs out.'**
  String get prismHint;

  /// No description provided for @orbitHint.
  ///
  /// In en, this message translates to:
  /// **'Pop the moving bubbles and avoid the red ones.'**
  String get orbitHint;

  /// No description provided for @playzoPlus.
  ///
  /// In en, this message translates to:
  /// **'Playzo'**
  String get playzoPlus;

  /// No description provided for @moreGames.
  ///
  /// In en, this message translates to:
  /// **'More games'**
  String get moreGames;

  /// No description provided for @myGames.
  ///
  /// In en, this message translates to:
  /// **'My games'**
  String get myGames;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resume;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video preview'**
  String get video;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'This build needs a valid HTTPS API address.'**
  String get unavailable;

  /// No description provided for @logoutProblem.
  ///
  /// In en, this message translates to:
  /// **'Signed out on this device. Server revocation could not be confirmed.'**
  String get logoutProblem;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notices;

  /// No description provided for @viewNotice.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewNotice;

  /// No description provided for @noNotices.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotices;

  /// No description provided for @pushOn.
  ///
  /// In en, this message translates to:
  /// **'Device notifications'**
  String get pushOn;

  /// No description provided for @pushHint.
  ///
  /// In en, this message translates to:
  /// **'Get game updates on this device. Turn them off at any time.'**
  String get pushHint;

  /// No description provided for @pushChallenges.
  ///
  /// In en, this message translates to:
  /// **'Challenge reminders'**
  String get pushChallenges;

  /// No description provided for @pushDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow Playzo notifications in device settings, then try again.'**
  String get pushDenied;

  /// No description provided for @pushUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Push isn’t configured for this build. You can still read your inbox.'**
  String get pushUnavailable;

  /// No description provided for @pushError.
  ///
  /// In en, this message translates to:
  /// **'Could not update notifications. Check your connection and try again.'**
  String get pushError;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @unlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get unlike;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @liveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one is playing live right now'**
  String get liveEmpty;

  /// No description provided for @allowWatch.
  ///
  /// In en, this message translates to:
  /// **'Allow requests to watch me'**
  String get allowWatch;

  /// No description provided for @allowWatchHint.
  ///
  /// In en, this message translates to:
  /// **'Nobody watches without your approval. One viewer at a time.'**
  String get allowWatchHint;

  /// No description provided for @demoTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-play demos'**
  String get demoTitle;

  /// No description provided for @demoHint.
  ///
  /// In en, this message translates to:
  /// **'A robot plays by itself. This is not a real person.'**
  String get demoHint;

  /// No description provided for @robot.
  ///
  /// In en, this message translates to:
  /// **'Robot'**
  String get robot;

  /// No description provided for @wantsWatch.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to watch you play'**
  String wantsWatch(String name);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @watchedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} is watching'**
  String watchedBy(String name);

  /// No description provided for @waitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to accept…'**
  String waitingFor(String name);

  /// No description provided for @watchDeclined.
  ///
  /// In en, this message translates to:
  /// **'The request was declined or expired'**
  String get watchDeclined;

  /// No description provided for @watchBusy.
  ///
  /// In en, this message translates to:
  /// **'Someone is already watching this player'**
  String get watchBusy;

  /// No description provided for @watchEnded.
  ///
  /// In en, this message translates to:
  /// **'The session ended'**
  String get watchEnded;

  /// No description provided for @hostIdle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the next game…'**
  String get hostIdle;

  /// No description provided for @removeViewer.
  ///
  /// In en, this message translates to:
  /// **'Remove viewer'**
  String get removeViewer;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// No description provided for @micOn.
  ///
  /// In en, this message translates to:
  /// **'Turn microphone on'**
  String get micOn;

  /// No description provided for @micOff.
  ///
  /// In en, this message translates to:
  /// **'Mute microphone'**
  String get micOff;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in your device settings.'**
  String get micDenied;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Block and report'**
  String get report;

  /// No description provided for @reported.
  ///
  /// In en, this message translates to:
  /// **'Player blocked and reported'**
  String get reported;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get openChat;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Ready offline'**
  String get offlineReady;

  /// No description provided for @offlineRound.
  ///
  /// In en, this message translates to:
  /// **'You’re offline. This score was not saved to your account.'**
  String get offlineRound;

  /// No description provided for @playOffline.
  ///
  /// In en, this message translates to:
  /// **'Play offline'**
  String get playOffline;

  /// No description provided for @livePrivacy.
  ///
  /// In en, this message translates to:
  /// **'When you accept a viewer, they see your game and you can chat by text or voice. We do not record the game, voice or messages. Your microphone stays off until you turn it on.'**
  String get livePrivacy;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the player. Please try again.'**
  String get connectionFailed;

  /// No description provided for @liveListed.
  ///
  /// In en, this message translates to:
  /// **'While this is on, your name and current game appear in the Live list.'**
  String get liveListed;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'pt',
    'ru',
    'ur',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return StringsAr();
    case 'bn':
      return StringsBn();
    case 'de':
      return StringsDe();
    case 'en':
      return StringsEn();
    case 'es':
      return StringsEs();
    case 'fr':
      return StringsFr();
    case 'hi':
      return StringsHi();
    case 'id':
      return StringsId();
    case 'pt':
      return StringsPt();
    case 'ru':
      return StringsRu();
    case 'ur':
      return StringsUr();
    case 'zh':
      return StringsZh();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
