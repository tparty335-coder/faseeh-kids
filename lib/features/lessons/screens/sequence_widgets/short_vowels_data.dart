import 'package:faseeh_kids/core/theme/app_semantic_colors.dart';

List<Map<String, dynamic>> getShortVowelsHarakatForLetter(String letter) {
  if (letter == 'ث') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (ثَ)',
        'vowelMark': 'ثَ',
        'color': AppSemanticColors.redAccent,
        'vowelAudio': 'audio/lessons/thaa/sounds/thaa_fatha.mp3',
        'explanation': 'الْفَتْحَةُ عِبَارَةٌ عَنْ شَرْطَةٍ تُوضَعُ فَوْقَ الْحَرْفِ فَتُحَوِّلُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (ثَ)',
        'ruleAudio': 'audio/lessons/thaa/sounds/thaa_fatha_rule.mp3',
        'examples': [
          {
            'word': 'ثَلْج',
            'position': 'ثَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/thaa/final/thaa_word_p1_4.mp3',
            'image': 'assets/images/lessons/thaa/sounds/thalj.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (ثُ)',
        'vowelMark': 'ثُ',
        'color': AppSemanticColors.deepAmber,
        'vowelAudio': 'audio/lessons/thaa/sounds/thaa_damma.mp3',
        'explanation': 'الضَّمَّةُ تُوضَعُ فَوْقَ الْحَرْفِ وَتُغَيِّرُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (ثُ)',
        'ruleAudio': 'audio/lessons/thaa/sounds/thaa_damma_rule.mp3',
        'examples': [
          {
            'word': 'ثُعْبَان',
            'position': 'ثَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/thaa/final/thaa_word_p1_3.mp3',
            'image': 'assets/images/lessons/thaa/sounds/thoban.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (ثِ)',
        'vowelMark': 'ثِ',
        'color': AppSemanticColors.brightBlue,
        'vowelAudio': 'audio/lessons/thaa/sounds/thaa_kasra.mp3',
        'explanation': 'الشَّرْطَةُ الَّتِي تُوضَعُ أَسْفَلَ الْحَرْفِ تُسَمَّى كَسْرَةً وَتُغَيِّرُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (ثِ)',
        'ruleAudio': 'audio/lessons/thaa/sounds/thaa_kasra_rule.mp3',
        'examples': [
          {
            'word': 'ثِمَار',
            'position': 'ثَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/thaa/final/thaa_word_p1_1.mp3',
            'image': 'assets/images/lessons/thaa/sounds/thimar.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (ثْ)',
        'vowelMark': 'ثْ',
        'color': AppSemanticColors.warmBrown,
        'vowelAudio': 'audio/letters/short_vowels/thaa_sukun.mp3',
        'explanation': 'يُوضَعُ السُّكُونُ فَوْقَ الْحَرْفِ فَيَكُونُ بِدُونِ حَرَكَةٍ (ثْ)',
        'ruleAudio': 'audio/lessons/thaa/sounds/thaa_sukoon_rule.mp3',
        'examples': [
          {
            'word': 'اِثْنَان',
            'position': 'ثَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/thaa/sounds/word_athnan.mp3',
            'image': 'assets/images/lessons/thaa/sounds/athnan.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ج') {
      return [
        {
          'id': 'fatha',
          'label': 'الْفَتْحَةُ (جَ)',
          'vowelMark': 'جَ',
          'color': AppSemanticColors.redAccent,
          'vowelAudio': 'audio/lessons/jeem/sounds/jeem_fatha.mp3',
          'explanation': 'الْفَتْحَةُ عِبَارَةٌ عَنْ شَرْطَةٍ تُوضَعُ فَوْقَ الْحَرْفِ فَتُحَوِّلُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (جَ)',
          'ruleAudio': 'audio/lessons/jeem/sounds/jeem_fatha_rule.mp3',
          'examples': [
            {
              'word': 'جَزَر',
              'position': 'جِيمٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
              'audio': 'audio/lessons/jeem/sounds/word_jazar.mp3',
              'image': 'assets/images/lessons/jeem/sounds/jazar.webp',
            },
          ],
        },
        {
          'id': 'damma',
          'label': 'الضَّمَّةُ (جُ)',
          'vowelMark': 'جُ',
          'color': AppSemanticColors.deepAmber,
          'vowelAudio': 'audio/letters/short_vowels/jeem_damma.mp3',
          'explanation': 'الضَّمَّةُ تُوضَعُ فَوْقَ الْحَرْفِ وَتُغَيِّرُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (جُ)',
          'ruleAudio': 'audio/letters/phrases/jeem_damma_demo.mp3',
          'examples': [
            {
              'word': 'رَجُل',
              'position': 'جِيمٌ مَضْمُومَةٌ فِي وَسَطِ الْكَلِمَةِ',
              'audio': 'audio/lessons/jeem/sounds/word_rejal.mp3',
              'image': 'assets/images/lessons/jeem/sounds/rejal.webp',
            },
          ],
        },
        {
          'id': 'kasra',
          'label': 'الْكَسْرَةُ (جِ)',
          'vowelMark': 'جِ',
          'color': AppSemanticColors.brightBlue,
          'vowelAudio': 'audio/letters/short_vowels/jeem_kasra.mp3',
          'explanation': 'الشَّرْطَةُ الَّتِي تُوضَعُ أَسْفَلَ الْحَرْفِ تُسَمَّى كَسْرَةً وَتُغَيِّرُ صَوْتَ الْحَرْفِ دَاخِلَ الْكَلِمَةِ إِلَى (جِ)',
          'ruleAudio': 'audio/letters/phrases/jeem_kasra_demo.mp3',
          'examples': [
            {
              'word': 'جِذْر',
              'position': 'جِيمٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
              'audio': 'audio/lessons/jeem/sounds/word_juthoor.mp3',
              'image': 'assets/images/lessons/jeem/sounds/juthoor.webp',
            },
          ],
        },
        {
          'id': 'sukoon',
          'label': 'عَلَامَةُ السُّكُونِ (جْ)',
          'vowelMark': 'جْ',
          'color': AppSemanticColors.warmBrown,
          'vowelAudio': 'audio/lessons/jeem/sounds/jeem_sukoon.mp3',
          'explanation': 'يُوضَعُ السُّكُونُ فَوْقَ الْحَرْفِ جِيم فَيَكُونُ بِدُونِ حَرَكَةٍ (جْ)',
          'ruleAudio': 'audio/lessons/jeem/sounds/jeem_sukoon_rule.mp3',
          'examples': [
            {
              'word': 'رِجْل',
              'position': 'جِيمٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
              'audio': 'audio/lessons/jeem/sounds/word_rejl.mp3',
              'image': 'assets/images/lessons/jeem/sounds/rejl.webp',
            },
          ],
        },
      ];
    }

    if (letter == 'ت') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (تَ)',
        'vowelMark': 'تَ',
        'color': AppSemanticColors.redAccent,
        'vowelAudio': 'audio/letters/short_vowels/taa_fatha.mp3',
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ مَائِلَةٌ تُوضَعُ فَوْقَ الْحَرْفِ فَيُصْبِحُ صَوْتُهُ (تَ)',
        'ruleAudio': 'audio/letters/short_vowels/taa_fatha_rule.mp3',
        'examples': [
          {
            'word': 'تَأْكُلُ',
            'position': 'تَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/taa/sounds/word_taakul.mp3',
            'image': 'assets/images/lessons/taa/sounds/taakul.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (تُ)',
        'vowelMark': 'تُ',
        'color': AppSemanticColors.deepAmber,
        'vowelAudio': 'audio/letters/short_vowels/taa_damma.mp3',
        'explanation': 'الضَّمَّةُ وَاوٌ صَغِيرَةٌ تُوضَعُ فَوْقَ الْحَرْفِ فَيُصْبِحُ صَوْتُهُ (تُ)',
        'ruleAudio': 'audio/letters/short_vowels/taa_damma_rule.mp3',
        'examples': [
          {
            'word': 'تُوتُ',
            'position': 'تَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/fishing/taa_toot.mp3',
            'image': 'assets/images/lessons/taa/sounds/toot.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (تِ)',
        'vowelMark': 'تِ',
        'color': AppSemanticColors.brightBlue,
        'vowelAudio': 'audio/letters/short_vowels/taa_kasra.mp3',
        'explanation': 'الْكَسْرَةُ شَرْطَةٌ مَائِلَةٌ تُوضَعُ تَحْتَ الْحَرْفِ فَيُصْبِحُ صَوْتُهُ (تِ)',
        'ruleAudio': 'audio/letters/short_vowels/taa_kasra_rule.mp3',
        'examples': [
          {
            'word': 'تِمْسَاحُ',
            'position': 'تَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/taa/sounds/word_timsah.mp3',
            'image': 'assets/images/lessons/taa/sounds/timsah.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (تْ)',
        'vowelMark': 'تْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ دَائِرَةٌ صَغِيرَةٌ تُوضَعُ فَوْقَ الْحَرْفِ فَيَسْكُنُ صَوْتُهُ (تْ)',
        'ruleAudio': 'audio/letters/short_vowels/taa_sukoon.mp3',
        'examples': [
          {
            'word': 'كَتْكُوتُ',
            'position': 'تَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/taa/sounds/word_katkoot.mp3',
            'image': 'assets/images/lessons/taa/sounds/katkoot.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ب') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (بَ)',
        'vowelMark': 'بَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْبَاءِ إِلَى (بَ)',
        'ruleAudio': 'audio/lessons/baa/sounds/baa_fatha_rule.mp3',
        'examples': [
          {
            'word': 'بَقَرَة',
            'position': 'بَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/fishing/ba52.mp3',
            'image': 'assets/images/lessons/baa/sounds/baqara.webp',
          },
          {
            'word': 'بَاب',
            'position': 'بَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/letters/long_vowels/baa_madd_alif.mp3',
            'image': 'assets/images/lessons/baa/sounds/bab.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (بُ)',
        'vowelMark': 'بُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْبَاءِ إِلَى (بُ)',
        'ruleAudio': 'audio/lessons/baa/sounds/baa_damma_rule.mp3',
        'examples': [
          {
            'word': 'بُرْج',
            'position': 'بَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/fishing/ba56.mp3',
            'image': 'assets/images/lessons/baa/sounds/borg.webp',
          },
          {
            'word': 'يَكْتُبُ',
            'position': 'بَاءٌ مَضْمُومَةٌ فِي آخِرِ الْكَلِمَةِ (مَرْفُوع)',
            'audio': 'audio/lessons/baa/sounds/word_yaktb.mp3',
            'image': 'assets/images/lessons/baa/sounds/yaktb.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (بِ)',
        'vowelMark': 'بِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ شَرْطَةٌ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْبَاءِ إِلَى (بِ)',
        'ruleAudio': 'audio/lessons/baa/sounds/baa_kasra_rule.mp3',
        'examples': [
          {
            'word': 'بِطِّيخ',
            'position': 'بَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/baa/sounds/word_betteekh.mp3',
            'image': 'assets/images/lessons/baa/sounds/betteekh.webp',
          },
          {
            'word': 'بِنْت',
            'position': 'بَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/baa/sounds/word_bint.mp3',
            'image': 'assets/images/lessons/baa/sounds/bint.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (بْ)',
        'vowelMark': 'بْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الْبَاءِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (بْ)',
        'ruleAudio': 'audio/letters/short_vowels/baa_sukoon.mp3',
        'examples': [
          {
            'word': 'إِبْرَة',
            'position': 'بَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/baa/words/p2_ibra.mp3',
            'image': 'assets/images/lessons/baa/sounds/ibra.webp',
          },
          {
            'word': 'يَكْتُبْ',
            'position': 'بَاءٌ سَاكِنَةٌ فِي آخِرِ الْكَلِمَةِ (عِنْدَ الْوَقْفِ)',
            'audio': 'audio/lessons/baa/words/p2_yaktb.mp3',
            'image': 'assets/images/lessons/baa/sounds/yaktb.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ح') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (حَ)',
        'vowelMark': 'حَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْحَاءِ إِلَى (حَ)',
        'ruleAudio': 'audio/letters/phrases/haa_h_fatha_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/haa_h_fatha.mp3',
        'examples': [
          {
            'word': 'حَوْض',
            'position': 'حَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/ha/sounds/word_hawd.mp3',
            'image': 'assets/images/lessons/ha/ha_word_hujra.webp',
          },
          {
            'word': 'حَمَامَة',
            'position': 'حَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/match/ha/ha_match_3.mp3',
            'image': 'assets/images/lessons/ha/ha_word_haal2.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (حُ)',
        'vowelMark': 'حُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْحَاءِ إِلَى (حُ)',
        'ruleAudio': 'audio/letters/phrases/haa_h_damma_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/haa_h_damma.mp3',
        'examples': [
          {
            'word': 'حُبُوب',
            'position': 'حَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/ha/final/ha_word_p2_2.mp3',
            'image': 'assets/images/lessons/ha/ha_word_hoot2.webp',
          },
          {
            'word': 'لُحُوم',
            'position': 'حَاءٌ مَضْمُومَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/games/match/ha/ha_match_4.mp3',
            'image': 'assets/images/lessons/ha/ha_word_hoot.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (حِ)',
        'vowelMark': 'حِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْحَاءِ إِلَى (حِ)',
        'ruleAudio': 'audio/letters/phrases/haa_h_kasra_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/haa_h_kasra.mp3',
        'examples': [
          {
            'word': 'حِصَان',
            'position': 'حَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/match/ha/ha_match_2.mp3',
            'image': 'assets/images/lessons/ha/ha_word_hisaan.webp',
          },
          {
            'word': 'حِمَار',
            'position': 'حَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/ha/final/ha_word_p3_1.mp3',
            'image': 'assets/images/lessons/ha/ha_word_himaar.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (حْ)',
        'vowelMark': 'حْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الْحَاءِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (حْ)',
        'ruleAudio': 'audio/lessons/ha/sounds/ha_sukoon_rule.mp3',
        'vowelAudio': 'audio/letters/short_vowels/haa_h_sukoon.mp3',
        'examples': [
          {
            'word': 'أَحْمَد',
            'position': 'حَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/ha/sounds/word_ahmad.mp3',
            'image': 'assets/images/lessons/ha/sounds/nahl.webp',
          },
          {
            'word': 'نَحْل',
            'position': 'حَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/ha/sounds/word_nahl.mp3',
            'image': 'assets/images/lessons/ha/sounds/bahr.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'خ') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (خَ)',
        'vowelMark': 'خَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْخَاءِ إِلَى (خَ)',
        'ruleAudio': 'audio/lessons/kha/sounds/kha_fatha_rule.mp3',
        'examples': [
          {
            'word': 'خَرُوف',
            'position': 'خَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p1_3.mp3',
            'image': 'assets/images/lessons/kha/kha_fatha_kharuf.webp',
          },
          {
            'word': 'خَسّ',
            'position': 'خَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p1_2.mp3',
            'image': 'assets/images/lessons/kha/kha_fatha_khatam.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (خُ)',
        'vowelMark': 'خُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْخَاءِ إِلَى (خُ)',
        'ruleAudio': 'audio/lessons/kha/sounds/kha_damma_rule.mp3',
        'examples': [
          {
            'word': 'خُبْز',
            'position': 'خَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p2_3.mp3',
            'image': 'assets/images/lessons/kha/kha_damma_khubz.webp',
          },
          {
            'word': 'خُلُود',
            'position': 'خَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p1_1.mp3',
            'image': 'assets/images/lessons/kha/kha_damma_khuruj.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (خِ)',
        'vowelMark': 'خِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الْخَاءِ إِلَى (خِ)',
        'ruleAudio': 'audio/lessons/kha/sounds/kha_kasra_rule.mp3',
        'examples': [
          {
            'word': 'خِيَار',
            'position': 'خَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p1_4.mp3',
            'image': 'assets/images/lessons/kha/kha_kasra_khiyar.webp',
          },
          {
            'word': 'بِطِّيخ',
            'position': 'خَاءٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p3_4.mp3',
            'image': 'assets/images/lessons/kha/kha_kasra_kheema.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (خْ)',
        'vowelMark': 'خْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الْخَاءِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (خْ)',
        'ruleAudio': 'audio/lessons/kha/sounds/kha_sukoon_rule.mp3',
        'examples': [
          {
            'word': 'مَطْبَخ',
            'position': 'خَاءٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p2_2.mp3',
            'image': 'assets/images/lessons/kha/kha_sukoon_makhbaz.webp',
          },
          {
            'word': 'أُخْتِي',
            'position': 'خَاءٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/kha/final/kha_word_p2_4.mp3',
            'image': 'assets/images/lessons/kha/kha_sukoon_nakhl.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'د') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (دَ)',
        'vowelMark': 'دَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الدَّالِ إِلَى (دَ)',
        'ruleAudio': 'audio/letters/short_vowels/daal_fatha.mp3',
        'examples': [
          {
            'word': 'دَوَاء',
            'position': 'دَالٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/match/dal/dal_match_3.mp3',
            'image': 'assets/images/lessons/dal/dal_fatha_dub.webp',
          },
          {
            'word': 'دَرَّاجَة',
            'position': 'دَالٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dal/final/dal_word_p3_3.mp3',
            'image': 'assets/images/lessons/dal/dal_fatha_daraja.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (دُ)',
        'vowelMark': 'دُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الدَّالِ إِلَى (دُ)',
        'ruleAudio': 'audio/letters/short_vowels/daal_damma.mp3',
        'examples': [
          {
            'word': 'دُبّ',
            'position': 'دَالٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dal/sounds/word_dubb.mp3',
            'image': 'assets/images/lessons/dal/dal_damma_dukan.webp',
          },
          {
            'word': 'دُش',
            'position': 'دَالٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/match/dal/dal_match_4.mp3',
            'image': 'assets/images/lessons/dal/dal_damma_durba.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (دِ)',
        'vowelMark': 'دِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الدَّالِ إِلَى (دِ)',
        'ruleAudio': 'audio/letters/short_vowels/daal_kasra.mp3',
        'examples': [
          {
            'word': 'دِيك',
            'position': 'دَالٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dal/final/dal_word_p1_2.mp3',
            'image': 'assets/images/lessons/dal/dal_kasra_deek.webp',
          },
          {
            'word': 'دِمَاغ',
            'position': 'دَالٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/games/fishing/dal/dal_fishing_2.mp3',
            'image': 'assets/images/lessons/dal/dal_kasra_dirham.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (دْ)',
        'vowelMark': 'دْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الدَّالِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (دْ)',
        'ruleAudio': 'audio/letters/short_vowels/daal_sukoon.mp3',
        'examples': [
          {
            'word': 'وَرْد',
            'position': 'دَالٌ سَاكِنَةٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dal/sounds/word_ward.mp3',
            'image': 'assets/images/lessons/dal/dal_sukoon_ward.webp',
          },
          {
            'word': 'أَسَد',
            'position': 'دَالٌ سَاكِنَةٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/letters/words/alif_word.mp3',
            'image': 'assets/images/lessons/dal/dal_sukoon_asad.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ذ') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (ذَ)',
        'vowelMark': 'ذَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الذَّالِ إِلَى (ذَ)',
        'ruleAudio': 'audio/letters/short_vowels/dhaal_fatha.mp3',
        'examples': [
          {
            'word': 'ذَهَب',
            'position': 'ذَالٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/sounds/word_dhahab.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_fatha_thahab.webp',
          },
          {
            'word': 'ذَيْل',
            'position': 'ذَالٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/final/dhaal_word_p1_3.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_fatha_theeb.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (ذُ)',
        'vowelMark': 'ذُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الذَّالِ إِلَى (ذُ)',
        'ruleAudio': 'audio/letters/short_vowels/dhaal_damma.mp3',
        'examples': [
          {
            'word': 'ذُرَة',
            'position': 'ذَالٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/sounds/word_dhura.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_damma_thurah.webp',
          },
          {
            'word': 'أُذُن',
            'position': 'ذَالٌ مَضْمُومَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/games/match/dhaal/dhaal_match_3.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_damma_thubab.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (ذِ)',
        'vowelMark': 'ذِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الذَّالِ إِلَى (ذِ)',
        'ruleAudio': 'audio/letters/short_vowels/dhaal_kasra.mp3',
        'examples': [
          {
            'word': 'ذِئْب',
            'position': 'ذَالٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/final/dhaal_word_p1_1.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_kasra_theeb.webp',
          },
          {
            'word': 'ذِرَاع',
            'position': 'ذَالٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/final/dhaal_word_p4_1.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_kasra_thikra.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (ذْ)',
        'vowelMark': 'ذْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الذَّالِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (ذْ)',
        'ruleAudio': 'audio/letters/short_vowels/dhaal_sukoon.mp3',
        'examples': [
          {
            'word': 'تِلْمِيذ',
            'position': 'ذَالٌ سَاكِنَةٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/games/fishing/dhaal/dhaal_fishing_4.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_sukoon_qunfuth.webp',
          },
          {
            'word': 'جَذْر',
            'position': 'ذَالٌ سَاكِنَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/dhaal/final/dhaal_word_p4_2.mp3',
            'image': 'assets/images/lessons/dhaal/dhaal_sukoon_jathr.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'س') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (سَ)',
        'vowelMark': 'سَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'نَفْتَحُ الْفَمَ عِنْدَ نُطْقِ حَرْفِ السِّينِ (سَ)',
        'ruleAudio': 'audio/letters/phrases/seen_fatha_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/seen_fatha.mp3',
        'examples': [
          {
            'word': 'سَمَكَة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p2_1.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p2_card_1.webp',
          },
          {
            'word': 'سَاعَة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p3_2.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p3_card_2.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (سُ)',
        'vowelMark': 'سُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'نَضُمُّ الشَّفَتَيْنِ عِنْدَ نُطْقِ حَرْفِ السِّينِ (سُ)',
        'ruleAudio': 'audio/letters/phrases/seen_damma_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/seen_damma.mp3',
        'examples': [
          {
            'word': 'سُلَحْفَاة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/games/circus/seen/seen_circus_2.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p3_card_3.webp',
          },
          {
            'word': 'يَرْسُمُ',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p2_2.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p2_card_2.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (سِ)',
        'vowelMark': 'سِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'نَخْفِضُ الْفَكَّ عِنْدَ نُطْقِ حَرْفِ السِّينِ (سِ)',
        'ruleAudio': 'audio/letters/phrases/seen_kasra_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/seen_kasra.mp3',
        'examples': [
          {
            'word': 'بِرْسِيم',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p3_1.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p3_card_1.webp',
          },
          {
            'word': 'تَغْسَل',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p2_3.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p2_card_3.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (سْ)',
        'vowelMark': 'سْ',
        'color': AppSemanticColors.leafGreen,
        'explanation': 'نَقِفُ عَلَى حَرْفِ السِّينِ بِسُكُونٍ هَادِئٍ (سْ)',
        'ruleAudio': 'audio/letters/short_vowels/seen_sukoon.mp3',
        'vowelAudio': 'audio/letters/short_vowels/seen_sukoon.mp3',
        'examples': [
          {
            'word': 'فُسْتَان',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p1_2.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p1_card_2.webp',
          },
          {
            'word': 'كُرْسِي',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/seen/final/seen_word_p1_1.mp3',
            'image': 'assets/images/lessons/seen/seen_words_p1_card_1.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ز') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (زَ)',
        'vowelMark': 'زَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'نَفْتَحُ الْفَمَ عِنْدَ نُطْقِ حَرْفِ الزَّايِ (زَ)',
        'ruleAudio': 'audio/letters/phrases/zaay_fatha_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/zaay_fatha.mp3',
        'examples': [
          {
            'word': 'زَهْرَة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/lessons/zaay/sounds/word_zahra.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p1_card_1.webp',
          },
          {
            'word': 'زَيْتُون',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/lessons/zaay/sounds/word_zaytoon.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p3_card_1.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (زُ)',
        'vowelMark': 'زُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'نَضُمُّ الشَّفَتَيْنِ عِنْدَ نُطْقِ حَرْفِ الزَّايِ (زُ)',
        'ruleAudio': 'audio/letters/phrases/zaay_damma_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/zaay_damma.mp3',
        'examples': [
          {
            'word': 'زُجَاجَة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/games/beehive/zaay/zaay_beehive_3.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p2_card_2.webp',
          },
          {
            'word': 'مَرْزُوق',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/lessons/zaay/final/zaay_word_p2_1.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p2_card_1.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (زِ)',
        'vowelMark': 'زِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'نَخْفِضُ الْفَكَّ عِنْدَ نُطْقِ حَرْفِ الزَّايِ (زِ)',
        'ruleAudio': 'audio/letters/phrases/zaay_kasra_demo.mp3',
        'vowelAudio': 'audio/letters/short_vowels/zaay_kasra.mp3',
        'examples': [
          {
            'word': 'زِينَة',
            'position': 'أَوَّلُ الْكَلِمَةِ',
            'audio': 'audio/lessons/zaay/sounds/word_zeen.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p1_card_3.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (زْ)',
        'vowelMark': 'زْ',
        'color': AppSemanticColors.leafGreen,
        'explanation': 'نَقِفُ عَلَى حَرْفِ الزَّايِ بِسُكُونٍ هَادِئٍ (زْ)',
        'ruleAudio': 'audio/lessons/zaay/sounds/zaay_sukoon_rule.mp3',
        'examples': [
          {
            'word': 'مَزْرَعَة',
            'position': 'وَسَطُ الْكَلِمَةِ',
            'audio': 'audio/games/beehive/zaay/zaay_beehive_4.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p4_card_2.webp',
          },
          {
            'word': 'مَوْز',
            'position': 'آخِرُ الْكَلِمَةِ',
            'audio': 'audio/games/match/zaay/zaay_match_4.mp3',
            'image': 'assets/images/lessons/zaay/zaay_words_p4_card_4.webp',
          },
        ],
      },
    ];
  }

  if (letter == 'ر') {
    return [
      {
        'id': 'fatha',
        'label': 'الْفَتْحَةُ (رَ)',
        'vowelMark': 'رَ',
        'color': AppSemanticColors.redAccent,
        'explanation': 'الْفَتْحَةُ شَرْطَةٌ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الرَّاءِ إِلَى (رَ)',
        'ruleAudio': 'audio/letters/short_vowels/raa_fatha.mp3',
        'examples': [
          {
            'word': 'رَجُل',
            'position': 'رَاءٌ مَفْتُوحَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/final/raa_word_p1_1.mp3',
            'image': 'assets/images/lessons/raa/raa_fatha_rajul.webp',
          },
          {
            'word': 'فَرَاشَة',
            'position': 'رَاءٌ مَفْتُوحَةٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/final/raa_word_p3_3.mp3',
            'image': 'assets/images/lessons/raa/raa_fatha_raml.webp',
          },
        ],
      },
      {
        'id': 'damma',
        'label': 'الضَّمَّةُ (رُ)',
        'vowelMark': 'رُ',
        'color': AppSemanticColors.deepAmber,
        'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُحَوِّلُ صَوْتَ الرَّاءِ إِلَى (رُ)',
        'ruleAudio': 'audio/letters/short_vowels/raa_damma.mp3',
        'examples': [
          {
            'word': 'رُمَّان',
            'position': 'رَاءٌ مَضْمُومَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/final/raa_word_p1_2.mp3',
            'image': 'assets/images/lessons/raa/raa_damma_rumman.webp',
          },
          {
            'word': 'بُرْج',
            'position': 'رَاءٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/final/raa_word_p2_2.mp3',
            'image': 'assets/images/lessons/raa/raa_damma_rukab.webp',
          },
        ],
      },
      {
        'id': 'kasra',
        'label': 'الْكَسْرَةُ (رِ)',
        'vowelMark': 'رِ',
        'color': AppSemanticColors.brightBlue,
        'explanation': 'الْكَسْرَةُ أَسْفَلَ الْحَرْفِ تُحَوِّلُ صَوْتَ الرَّاءِ إِلَى (رِ)',
        'ruleAudio': 'audio/letters/short_vowels/raa_kasra.mp3',
        'examples': [
          {
            'word': 'رِيشَة',
            'position': 'رَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/sounds/word_reesha.mp3',
            'image': 'assets/images/lessons/raa/raa_kasra_reesha.webp',
          },
          {
            'word': 'رِيم',
            'position': 'رَاءٌ مَكْسُورَةٌ فِي أَوَّلِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/sounds/word_reem.mp3',
            'image': 'assets/images/lessons/raa/raa_kasra_reem.webp',
          },
        ],
      },
      {
        'id': 'sukoon',
        'label': 'عَلَامَةُ السُّكُونِ (رْ)',
        'vowelMark': 'رْ',
        'color': AppSemanticColors.warmBrown,
        'explanation': 'السُّكُونُ فَوْقَ الرَّاءِ يَجْعَلُهَا بِدُونِ حَرَكَةٍ فَتَسْكُنُ (رْ)',
        'ruleAudio': 'audio/letters/short_vowels/raa_sukoon.mp3',
        'examples': [
          {
            'word': 'قَارِب',
            'position': 'رَاءٌ فِي وَسَطِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/final/raa_word_p3_4.mp3',
            'image': 'assets/images/lessons/raa/raa_sukoon_bahr.webp',
          },
          {
            'word': 'صَقْر',
            'position': 'رَاءٌ سَاكِنَةٌ فِي آخِرِ الْكَلِمَةِ',
            'audio': 'audio/lessons/raa/sounds/word_saqr.mp3',
            'image': 'assets/images/lessons/raa/raa_sukoon_saqr.webp',
          },
        ],
      },
    ];
  }

  // افتراضي لحرف الألف (مطابقة للأسطوانة الأصلية ahdaf_a2)
  return [
    {
      'id': 'fatha',
      'label': 'الْفَتْحَةُ (أَ)',
      'vowelMark': 'أَ',
      'color': AppSemanticColors.redAccent,
      'explanation': 'الْفَتْحَةُ عِبَارَةٌ عَنْ شَرْطَةٍ تُوضَعُ فَوْقَ الْحَرْفِ فَيُصْبِحُ (أَ)',
      'ruleAudio': 'audio/stories/alif_fatha_rule.mp3',
      'examples': [
        {
          'word': 'أَكَلَ',
          'position': 'أَلِفٌ فِي أَوَّلِ الْكَلِمَةِ',
          'audio': 'audio/stories/alif_word_akala.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_akala.webp',
        },
        {
          'word': 'سَأَلَ',
          'position': 'أَلِفٌ فِي وَسَطِ الْكَلِمَةِ',
          'audio': 'audio/stories/alif_word_saala.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_saala.webp',
        },
        {
          'word': 'قَرَأَ',
          'position': 'أَلِفٌ فِي آخِرِ الْكَلِمَةِ',
          'audio': 'audio/stories/alif_word_qaraa.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_qaraa.webp',
        },
      ],
    },
    {
      'id': 'damma',
      'label': 'الضَّمَّةُ (أُ)',
      'vowelMark': 'أُ',
      'color': AppSemanticColors.deepAmber,
      'explanation': 'الضَّمَّةُ فَوْقَ الْحَرْفِ تُغَيِّرُ صَوْتَهُ إِلَى (أُ)',
      'ruleAudio': 'audio/stories/alif_damma_rule.mp3',
      'examples': [
        {
          'word': 'أُذُن',
          'position': '',
          'audio': 'audio/stories/alif_word_udhun.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_udhun.webp',
        },
        {
          'word': 'أُمِّي',
          'position': '',
          'audio': 'audio/stories/alif_word_ummi.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_ummi.webp',
        },
      ],
    },
    {
      'id': 'kasra',
      'label': 'الْكَسْرَةُ (إِ)',
      'vowelMark': 'إِ',
      'color': AppSemanticColors.brightBlue,
      'explanation': 'الشَّرْطَةُ الَّتِي تُوضَعُ أَسْفَلَ الْحَرْفِ تُسَمَّى كَسْرَةً (إِ)',
      'ruleAudio': 'audio/stories/alif_kasra_rule.mp3',
      'examples': [
        {
          'word': 'إِبْرَة',
          'position': '',
          'audio': 'audio/stories/alif_word_ibra.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_ibra.webp',
        },
        {
          'word': 'إِينَاس',
          'position': '',
          'audio': 'audio/stories/alif_word_inas.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_inas.webp',
        },
      ],
    },
    {
      'id': 'sukoon',
      'label': 'عَلَامَةُ السُّكُونِ (أْ)',
      'vowelMark': 'أْ',
      'color': AppSemanticColors.warmBrown,
      'explanation': 'السُّكُونُ فَوْقَ الْحَرْفِ يَجْعَلُ الْحَرْفَ بِدُونِ حَرَكَةٍ',
      'ruleAudio': 'audio/stories/alif_sukoon_rule.mp3',
      'examples': [
        {
          'word': 'فَأْس',
          'position': '',
          'audio': 'audio/stories/alif_word_faas.mp3',
          'image': 'assets/images/lessons/alif/alif_word_faas.webp',
        },
        {
          'word': 'رَأْس',
          'position': '',
          'audio': 'audio/stories/alif_word_ras_explain.mp3',
          'image': 'assets/images/lessons/alif/alif_scene_ras.webp',
        },
      ],
    },
  ];
}
