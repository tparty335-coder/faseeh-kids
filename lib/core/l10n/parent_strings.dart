import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:faseeh_kids/core/utils/app_error_reporter.dart';
import 'package:faseeh_kids/core/utils/constants.dart';

/// Supported languages for the Parent UI (curriculum stays 100% Arabic).
enum ParentLocale {
  ar('ar', 'العربية', true),
  en('en', 'English', false),
  fr('fr', 'Français', false);

  final String code;
  final String nativeLabel;
  final bool isRtl;
  const ParentLocale(this.code, this.nativeLabel, this.isRtl);

  static ParentLocale fromCode(String? code) {
    return ParentLocale.values.firstWhere(
      (l) => l.code == code,
      orElse: () => ParentLocale.ar,
    );
  }
}

class ParentLocaleNotifier extends Notifier<ParentLocale> {
  static const String _storageKey = 'parent_locale_v1';

  @override
  ParentLocale build() {
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        final saved = Hive.box(AppConstants.parentSettingsBox).get(_storageKey);
        if (saved is String) {
          return ParentLocale.fromCode(saved);
        }
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_locale_load');
    }
    return ParentLocale.ar;
  }

  void setLocale(ParentLocale next) {
    if (state == next) return;
    state = next;
    try {
      if (Hive.isBoxOpen(AppConstants.parentSettingsBox)) {
        Hive.box(AppConstants.parentSettingsBox).put(_storageKey, next.code);
      }
    } catch (e, stack) {
      AppErrorReporter.reportNonFatal(e, stack, reason: 'parent_locale_save');
    }
  }
}

final parentLocaleProvider =
    NotifierProvider<ParentLocaleNotifier, ParentLocale>(
  ParentLocaleNotifier.new,
);

/// Strongly typed AR / EN / FR strings for Parent Gate, Dashboard, and Progress Report.
class ParentStrings {
  final ParentLocale locale;
  const ParentStrings(this.locale);

  bool get isRtl => locale.isRtl;

  String _pick(String ar, String en, String fr) {
    switch (locale) {
      case ParentLocale.ar:
        return ar;
      case ParentLocale.en:
        return en;
      case ParentLocale.fr:
        return fr;
    }
  }

  // Common
  String get back => _pick('رُجُوعٌ', 'Back', 'Retour');
  String get home => _pick('الرَّئِيسِيَّةُ', 'Home', 'Accueil');
  String get cancel => _pick('إلغاء', 'Cancel', 'Annuler');
  String get save => _pick('حفظ', 'Save', 'Enregistrer');
  String get add => _pick('إضافة', 'Add', 'Ajouter');
  String get delete => _pick('حذف', 'Delete', 'Supprimer');
  String get childName => _pick('اسم الطفل', 'Child name', 'Prénom');
  String get childAge => _pick('العمر', 'Age', 'Âge');
  String get years => _pick('سنوات', 'years', 'ans');
  String get nameTooShort => _pick(
        'الرجاء إدخال اسم مكوّن من حرفين على الأقل',
        'Please enter at least 2 characters',
        'Veuillez saisir au moins 2 caractères',
      );
  String formatDays(int days) {
    if (locale == ParentLocale.ar) {
      if (days == 1) return 'يوم واحد';
      if (days == 2) return 'يومان';
      if (days >= 3 && days <= 10) return '$days أيام';
      return '$days يوماً';
    }
    if (locale == ParentLocale.en) {
      return days == 1 ? '1 day' : '$days days';
    }
    return days == 1 ? '1 jour' : '$days jours';
  }

  // Parent Gate
  String get gateTitle => _pick('بَوَّابَةُ الْآبَاءِ', 'Parent Gate', 'Accès parents');
  String get gateLockedTitle => _pick(
        'تم قفل الشاشة مؤقتاً',
        'Screen temporarily locked',
        'Écran verrouillé temporairement',
      );
  String gateLockedWait(String sec) => _pick(
        'يرجى المحاولة بعد $sec ثانية',
        'Please try again in $sec seconds',
        'Réessayez dans $sec secondes',
      );
  String get gateHeading => _pick(
        'هذا القسم مخصص للآباء',
        'For Parents Only',
        'Espace réservé aux parents',
      );
  String get gateSubtitle => _pick(
        'يرجى حل المسألة التالية للمتابعة:',
        'Solve this problem to continue:',
        'Résolvez ce calcul pour continuer :',
      );
  String get gateNoTimer => _pick(
        'خذ وقتك — لا يوجد عدّاد زمني',
        'Take your time — no countdown',
        'Prenez votre temps — sans chrono',
      );
  String get gateWrongTry => _pick(
        'إجابة غير صحيحة، حاول مرة أخرى',
        'Incorrect answer, try again',
        'Réponse incorrecte, réessayez',
      );
  String get gateBackspaceLabel => _pick('مسح الرقم', 'Delete digit', 'Effacer');

  // Parent Dashboard
  String get dashboardTitle => _pick(
        'لَوْحَةُ تَحَكُّمِ الْآبَاءِ',
        'Parent Dashboard',
        'Tableau de bord parents',
      );
  String get detailedReportTooltip => _pick(
        'التقرير التفصيلي',
        'Detailed Report',
        'Rapport détaillé',
      );
  String get activeChildLabel => _pick('الطفل النشط', 'Active child', 'Enfant actif');
  String get progressReport => _pick('تقرير التقدم', 'Progress Report', 'Rapport de progrès');
  String get lettersMastered => _pick('الحروف المتقنة', 'Letters mastered', 'Lettres maîtrisées');
  String outOf28(int n) => _pick('$n من 28', '$n of 28', '$n sur 28');
  String get timeToday => _pick('الوقت اليوم', 'Time today', 'Temps du jour');
  String minutes(int m) => _pick('$m دقيقة', '$m min', '$m min');
  String get accuracy => _pick('الدقة', 'Accuracy', 'Précision');
  String get streak => _pick('الاستمرارية', 'Streak', 'Série');
  String get assessmentTitle => _pick(
        'مركز القياس والخطة العلاجية',
        'Assessment & Practice Clinic',
        'Évaluation & révision',
      );
  String assessmentSummaryHint({
    required bool hasWeaknesses,
    required bool hasQuestions,
    required String fallbackAr,
  }) {
    if (locale == ParentLocale.ar) return fallbackAr;
    if (!hasQuestions) {
      return _pick(
        fallbackAr,
        'Start Unit 1 quiz to diagnose strengths, or open a guided clinic track below.',
        'Lancez le quiz de l’unité 1 pour évaluer les acquis, ou ouvrez un atelier ciblé.',
      );
    }
    if (!hasWeaknesses) {
      return _pick(
        fallbackAr,
        'Great progress! No weak letters detected right now — keep practicing for fluency.',
        'Excellent progrès ! Aucune lettre faible détectée pour le moment.',
      );
    }
    return _pick(
      fallbackAr,
      'Personalized practice plan ready based on recent quiz answers.',
      'Un plan de renforcement personnalisé est prêt d’après les derniers résultats.',
    );
  }
  String get localStatsTitle => _pick(
        'نشاط الجلسات منذ تفعيل القياس (بدون إعلانات)',
        'Activity Since Tracking Enabled (Ad-Free)',
        'Activité depuis le suivi (sans pub)',
      );
  String localStatsBody(int letters, int missions, int quizzes) => _pick(
        'حروف مكتملة: $letters • مهام يومية: $missions • اختبارات تحديد مستوى: $quizzes',
        'Lessons done: $letters • Daily missions: $missions • Placements: $quizzes',
        'Leçons : $letters • Missions : $missions • Évaluations : $quizzes',
      );
  String get backupCopyBtn => _pick(
        'نسخ نسخة احتياطية كاملة',
        'Copy Full Backup',
        'Copier la sauvegarde',
      );
  String get backupRestoreBtn => _pick(
        'استعادة من الحافظة',
        'Restore Backup',
        'Restaurer',
      );
  String get backupCopiedSnack => _pick(
        'تم نسخ النسخة الاحتياطية لجميع الأطفال إلى الحافظة بأمان.',
        'Full family backup copied to clipboard.',
        'Sauvegarde complète copiée dans le presse-papiers.',
      );
  String get backupRestoredSnack => _pick(
        'تمت استعادة بيانات جميع الأطفال والإعدادات بنجاح.',
        'Family profiles and progress restored successfully.',
        'Profils et progrès restaurés avec succès.',
      );
  String get backupInvalidSnack => _pick(
        'لم يُعثر على نسخة احتياطية صالحة أو أن الرمز غير متطابق.',
        'No valid backup found or checksum mismatch.',
        'Sauvegarde invalide ou somme de contrôle incorrecte.',
      );
  String unitsDone(int n) => _pick('$n / 4 وحدات', '$n / 4 units', '$n / 4 unités');
  String get unitExams => _pick('اختبارات الوحدات', 'Unit Quizzes', 'Quiz d’unité');
  String get remedialClinic => _pick(
        'عيادة التقوية والإتقان',
        'Mastery Clinic',
        'Atelier de renforcement',
      );
  String get appSettings => _pick('إعدادات التطبيق', 'App Settings', 'Paramètres');
  String get parentLanguageLabel => _pick(
        'لغة واجهة ولي الأمر',
        'Parent UI Language',
        'Langue de l’espace parent',
      );
  String get parentLanguageHint => _pick(
        'المنهج الدراسي للأطفال يبقى عربياً 100%',
        'Children’s curriculum remains 100% Arabic',
        'Le programme enfant reste 100% en arabe',
      );
  String dailyLimitTitle(int m) => _pick(
        'وقت الاستخدام اليومي: $m دقيقة',
        'Daily time limit: $m min',
        'Limite quotidienne : $m min',
      );
  String usedToday(int used, int eff, int bonus) => _pick(
        'المستخدم اليوم: $used من أصل $eff دقيقة${bonus > 0 ? ' (شامل +$bonus إضافية)' : ''}',
        'Used today: $used of $eff min${bonus > 0 ? ' (incl. +$bonus bonus)' : ''}',
        'Utilisé : $used sur $eff min${bonus > 0 ? ' (+$bonus bonus)' : ''}',
      );
  String get add15Min => _pick('+15 دقيقة اليوم', '+15 min today', '+15 min aujourd’hui');
  String get added15Snack => _pick(
        'تمت إضافة 15 دقيقة لليوم فقط.',
        'Added 15 extra minutes for today.',
        '15 minutes ajoutées pour aujourd’hui.',
      );
  String get resetTimer => _pick('تصفير العداد', 'Reset timer', 'Réinitialiser');
  String get resetTimerSnack => _pick(
        'تم تصفير عدّاد الاستخدام لهذا اليوم.',
        'Today’s usage timer has been reset.',
        'Le compteur du jour a été réinitialisé.',
      );
  String get sfxTitle => _pick('المؤثرات الصوتية', 'Sound Effects', 'Effets sonores');
  String get sfxDesc => _pick(
        'تشغيل أصوات التطبيق والتفاعلات',
        'Play interaction sound effects',
        'Activer les sons d’interaction',
      );
  String get musicTitle => _pick('الموسيقى الخلفية', 'Background Music', 'Musique de fond');
  String get musicDesc => _pick(
        'تشغيل الموسيقى الهادئة أثناء التعلم',
        'Play calm music while learning',
        'Jouer une musique douce',
      );
  String get nightTitle => _pick('الوضع الليلي', 'Dark Mode', 'Mode sombre');
  String get nightDesc => _pick(
        'تغيير ألوان التطبيق لتكون مريحة للعين',
        'Use eye-friendly dark colors',
        'Utiliser des couleurs reposantes',
      );
  String get unlockAllTitle => _pick(
        'فتح جميع الحروف للمراجعة الحرة',
        'Unlock all 28 letters',
        'Débloquer les 28 lettres',
      );
  String get unlockAllDesc => _pick(
        'السماح للطفل أو المعلم بتصفح جميع الحروف الـ 28 دون تقيد بالتسلسل',
        'Allow browsing all 28 letters without sequence lock',
        'Parcourir les 28 lettres librement',
      );
  String get accountsPrivacy => _pick(
        'إدارة الحسابات والخصوصية',
        'Profiles & Privacy',
        'Profils et confidentialité',
      );
  String addChildCount(int count, int max) => _pick(
        'إضافة طفل جديد ($count/$max)',
        'Add new child ($count/$max)',
        'Ajouter un enfant ($count/$max)',
      );
  String get maxChildrenReached => _pick(
        'الحد الأقصى 5 أطفال لكل جهاز.',
        'Maximum of 5 child profiles per device.',
        'Maximum de 5 profils enfants par appareil.',
      );
  String get editChild => _pick('تعديل بيانات الطفل', 'Edit child profile', 'Modifier le profil');
  String get deleteActiveChild => _pick(
        'حذف ملف الطفل الحالي',
        'Remove active child profile',
        'Supprimer ce profil enfant',
      );
  String get retakePlacement => _pick(
        'إعادة اختبار تحديد المستوى',
        'Retake placement quiz',
        'Refaire le test de niveau',
      );
  String get privacyPolicy => _pick('سياسة الخصوصية', 'Privacy Policy', 'Confidentialité');
  String get termsOfUse => _pick('شروط الاستخدام', 'Terms of Use', 'Conditions');
  String get deleteAccount => _pick(
        'حذف جميع البيانات',
        'Reset all data',
        'Tout réinitialiser',
      );
  String get deleteDialogTitle => _pick(
        'حذف الحساب وبيانات الأطفال',
        'Delete all profiles and progress',
        'Supprimer tous les profils',
      );
  String get deleteDialogBody => _pick(
        'هل أنت متأكد من حذف جميع ملفات الأطفال وبيانات التقدم والنجوم نهائياً من هذا الجهاز؟ لا يمكن التراجع عن هذا الإجراء.',
        'This permanently deletes all child profiles, progress, and stars on this device. This cannot be undone.',
        'Tous les profils, progrès et étoiles seront définitivement supprimés de cet appareil.',
      );
  String get confirmDeleteAll => _pick(
        'نعم، احذف جميع البيانات',
        'Yes, delete everything',
        'Oui, tout supprimer',
      );
  String get deletedAllSnack => _pick(
        'تم حذف جميع بيانات الحساب بنجاح.',
        'All account data has been deleted.',
        'Toutes les données ont été supprimées.',
      );
  String switchedProfileSnack(String name) => _pick(
        'تم التبديل إلى ملف: $name',
        'Switched to: $name',
        'Profil actif : $name',
      );
  String get addDialogTitle => _pick('إضافة طفل جديد', 'Add New Child', 'Nouvel enfant');
  String get editDialogTitle => _pick('تعديل بيانات الطفل', 'Edit Child', 'Modifier l’enfant');
  String get confirmDeleteOneTitle => _pick(
        'حذف ملف الطفل',
        'Remove child profile',
        'Supprimer ce profil',
      );
  String confirmDeleteOneBody(String name) => _pick(
        'سيتم حذف تقدّم "$name" فقط مع بقاء بقية الأطفال دون تغيير.',
        'Only "$name"\'s progress will be removed. Other siblings are untouched.',
        'Seuls les progrès de « $name » seront supprimés.',
      );

  // Progress Report
  String get reportTitle => _pick(
        'تَقْرِيرُ التَّقَدُّمِ التَّفْصِيلِيُّ',
        'Detailed Progress Report',
        'Rapport détaillé',
      );
  String get weeklyActivity => _pick(
        'النشاط الأسبوعي (دقائق)',
        'Weekly Activity (minutes)',
        'Activité hebdomadaire (min)',
      );
  List<String> get weekDaysShort => locale == ParentLocale.en
      ? const ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri']
      : locale == ParentLocale.fr
          ? const ['Sam', 'Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven']
          : const ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
  String get letterMastery => _pick('إتقان الحروف', 'Letter Mastery', 'Maîtrise des lettres');
  String get strongPoints => _pick('نقاط القوة', 'Strengths', 'Points forts');
  String get strongEmpty => _pick(
        'أكمل درساً أو اختباراً بنسبة إتقان 85% لتظهر الحروف المتقنة هنا.',
        'Complete a lesson or quiz at 85%+ to see mastered letters here.',
        'Terminez une leçon ou un quiz à 85%+ pour voir les lettres maîtrisées.',
      );
  String get needsPractice => _pick('يحتاج إلى تمرين', 'Needs Practice', 'À pratiquer');
  String get needsPracticeEmpty => _pick(
        'لا توجد حروف تحتاج إلى تمرين حالياً.',
        'No letters currently flagged for practice.',
        'Aucune lettre à renforcer pour le moment.',
      );
  String get streakTitle => _pick('الاستمرارية', 'Streak', 'Série active');
  String streakDesc(int days) => days > 0
      ? _pick(
          'تعلّم حقيقي لمدة ${formatDays(days)} متواصلة',
          'Real learning for ${formatDays(days)} in a row',
          'Apprentissage continu : ${formatDays(days)}',
        )
      : _pick(
          'ابدأ دقيقة واحدة اليوم لتفعيل سلسلة الاستمرارية!',
          'Practice 1 minute today to start your streak!',
          'Pratiquez 1 minute aujourd’hui pour lancer la série !',
        );

  // Parent Cloud Account (Firebase Auth + Firestore)
  String get cloudTitle => _pick(
        'الحساب السحابي لولي الأمر',
        'Parent Cloud Account',
        'Compte cloud parental',
      );
  String get cloudOfflineSubtitle => _pick(
        'يعمل محلياً فقط حالياً. سجّل دخولك اختيارياً لحفظ تقدّم أبنائك بين الأجهزة.',
        'Local-only mode. Optionally sign in to sync siblings’ progress across devices.',
        'Mode local uniquement. Connectez-vous pour synchroniser entre appareils.',
      );
  String cloudSignedInAs(String email) => _pick(
        'متصل بحساب: $email',
        'Signed in as: $email',
        'Connecté : $email',
      );
  String cloudPendingCount(int n) => _pick(
        'تعديلات بانتظار المزامنة: $n',
        'Pending changes: $n',
        'Modifications en attente : $n',
      );
  String get cloudSignInBtn => _pick(
        'تسجيل الدخول / إنشاء حساب',
        'Sign in / Create account',
        'Connexion / Créer un compte',
      );
  String get cloudSyncNowBtn => _pick('مزامنة الآن', 'Sync now', 'Synchroniser');
  String get cloudRestoreBtn => _pick('استعادة سحابية', 'Cloud restore', 'Restaurer');
  String get cloudSignOutBtn => _pick('تسجيل الخروج', 'Sign out', 'Déconnexion');
  String get cloudEmailLabel => _pick('البريد الإلكتروني لولي الأمر', 'Parent email', 'E-mail parental');
  String get cloudPasswordLabel => _pick('كلمة المرور (6+ أحرف)', 'Password (6+ chars)', 'Mot de passe (6+)');
  String get cloudParentOnlyNote => _pick(
        'بريد ولي الأمر فقط لحفظ النسخة الاحتياطية — لا يُستخدم للطفل أو للإعلانات.',
        'Parent email only for cloud backup — never used for the child or ads.',
        'E-mail parental uniquement pour la sauvegarde — sans publicité.',
      );
  String get cloudTabSignIn => _pick('دخول', 'Sign in', 'Connexion');
  String get cloudTabRegister => _pick('حساب جديد', 'Register', 'Inscription');
  String get cloudForgotPw => _pick('نسيت كلمة المرور؟', 'Forgot password?', 'Mot de passe oublié ?');
  String get cloudResetSent => _pick(
        'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك.',
        'Password reset link sent to your email.',
        'Lien de réinitialisation envoyé.',
      );
  String get cloudSyncedSnack => _pick(
        'تمت المزامنة السحابية بنجاح.',
        'Cloud sync completed.',
        'Synchronisation réussie.',
      );
  String get cloudSyncFailSnack => _pick(
        'تعذرت المزامنة حالياً. تحقق من الاتصال أو إعداد Firebase.',
        'Sync failed. Check connection or Firebase setup.',
        'Échec de synchronisation. Vérifiez la connexion.',
      );
  String get cloudInvalidEmail => _pick(
        'أدخل بريداً إلكترونياً صحيحاً.',
        'Enter a valid email address.',
        'Entrez une adresse e-mail valide.',
      );
  String get cloudShortPassword => _pick(
        'كلمة المرور يجب أن تكون 6 أحرف على الأقل.',
        'Password must be at least 6 characters.',
        '6 caractères minimum.',
      );
  String cloudAuthError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return _pick('بيانات الدخول غير صحيحة.', 'Invalid email or password.', 'Identifiants invalides.');
      case 'email-already-in-use':
        return _pick('هذا البريد مسجل مسبقاً.', 'This email is already registered.', 'Cet e-mail existe déjà.');
      case 'network-request-failed':
        return _pick('لا يوجد اتصال بالإنترنت.', 'No internet connection.', 'Pas de connexion internet.');
      case 'operation-not-allowed':
        return _pick(
          'يجب تفعيل تسجيل الدخول بالبريد من لوحة Firebase أولاً.',
          'Enable Email/Password sign-in in Firebase Console first.',
          'Activez Email/Mot de passe dans Firebase Console.',
        );
      case 'requires-recent-login':
        return _pick(
          'أعد تسجيل الدخول قبل حذف الحساب السحابي.',
          'Sign in again before deleting the cloud account.',
          'Reconnectez-vous avant de supprimer le compte.',
        );
      case 'no-backup':
        return _pick('لا توجد نسخة سحابية محفوظة بعد.', 'No cloud backup found yet.', 'Aucune sauvegarde cloud.');
      case 'backup-too-large':
        return _pick(
          'حجم النسخة الاحتياطية تجاوز الحد المسموح (900KB).',
          'Backup exceeds the 900KB cloud limit.',
          'La sauvegarde dépasse la limite de 900 Ko.',
        );
      case 'partial-delete-auth-failed':
        return _pick(
          'تم حذف النسخة السحابية لكن تعذّر حذف حساب الدخول بسبب الشبكة. أعد المحاولة لإكمال الحذف.',
          'Cloud backup was deleted, but removing the login account failed due to a network issue. Please retry to finish.',
          'La sauvegarde cloud a été supprimée, mais le compte de connexion reste actif (erreur réseau). Réessayez.',
        );
      default:
        return _pick('حدث خطأ أثناء المصادقة ($code).', 'Authentication error ($code).', 'Erreur ($code).');
    }
  }

  String get cloudRestoreConfirmTitle => _pick(
        'استبدال البيانات المحلية؟',
        'Replace local data?',
        'Remplacer les données locales ?',
      );
  String get cloudRestoreConfirmBody => _pick(
        'سيتم استبدال جميع ملفات الأطفال والتقدّم والإعدادات على هذا الجهاز بالنسخة السحابية. سيتم حفظ لقطة تراجع مؤقتة.',
        'All child profiles, progress, and settings on this device will be replaced by the cloud backup. A temporary undo snapshot will be saved.',
        'Tous les profils et progrès locaux seront remplacés par la sauvegarde cloud. Une annulation temporaire sera conservée.',
      );
  String get cloudRestoreConfirmAction => _pick('استعادة واستبدال', 'Restore & replace', 'Restaurer');
  String get cloudRestoreUndo => _pick('تراجع', 'Undo', 'Annuler');
  String get cloudRestoreUndoneSnack => _pick(
        'تم التراجع واستعادة البيانات السابقة.',
        'Restored your previous local data.',
        'Données précédentes restaurées.',
      );
  String get cloudDeleteReauthPrompt => _pick(
        'أدخل كلمة مرور الحساب السحابي لتأكيد حذف الحساب والنسخة السحابية نهائياً:',
        'Enter your parent account password to permanently delete the cloud account and backup:',
        'Entrez votre mot de passe pour supprimer définitivement le compte cloud :',
      );

  // Arabic Pronunciation Coach (explicit opt-in consent)
  String get pronunciationCoachTitle => _pick(
        'مدرّب النطق العربي (اختياري)',
        'Arabic Pronunciation Coach (optional)',
        'Coach de prononciation arabe (optionnel)',
      );
  String get pronunciationCoachDisclosure => _pick(
        'مُعطَّل افتراضياً. عند التفعيل يطلب إذن الميكروفون (RECORD_AUDIO) لتسجيل مقطع قصير (≤ 5 ثوانٍ) يُرسَل مشفّراً لتقييم النطق فقط ويُحذَف فوراً دون أي تخزين. النطق المرجعي بشري 100%. (التقييم السحابي يتطلب تفعيل الخادم).',
        'Off by default. When enabled, requests RECORD_AUDIO to send a short clip (≤ 5s) encrypted strictly for pronunciation scoring, then immediately discards it with zero storage. Reference audio is 100% human. (Cloud scoring requires server activation).',
        'Désactivé par défaut. Une fois activé, demande RECORD_AUDIO pour envoyer un court extrait (≤ 5 s) chiffré afin d’évaluer la prononciation, puis supprimé immédiatement sans stockage. Audio de référence 100 % humain. (Nécessite l’activation du serveur).',
      );
  String get pronunciationCoachEnabledSnack => _pick(
        'تم تفعيل مدرّب النطق العربي لهذا الجهاز.',
        'Arabic Pronunciation Coach enabled on this device.',
        'Coach de prononciation arabe activé sur cet appareil.',
      );
  String get pronunciationCoachDisabledSnack => _pick(
        'تم تعطيل مدرّب النطق وإلغاء أي تسجيل مؤقت.',
        'Arabic Pronunciation Coach disabled and temp audio cleared.',
        'Coach de prononciation désactivé et audio temporaire supprimé.',
      );
}

final parentStringsProvider = Provider<ParentStrings>((ref) {
  return ParentStrings(ref.watch(parentLocaleProvider));
});
