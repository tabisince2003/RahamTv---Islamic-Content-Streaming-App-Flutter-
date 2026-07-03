import '../models/wazifa_model.dart';

class WazaifData {
  WazaifData._();

  static const String allCategory = 'All';

  static const List<String> categories = [
    allCategory,
    'Eating & Drinking',
    'Sleeping',
    'Home & Toilet',
    'Travel',
    'Masjid',
    'Clothing & Daily',
  ];

  static List<WazifaModel> get wazaif => [
    // ── Eating & Drinking ──
    const WazifaModel(
      id: 1,
      title: 'Dua Before Eating',
      arabicText: 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
      pronunciation: 'Bismillahi Wa Ala Barakatillah',
      translation: 'In the name of Allah and with the blessings of Allah I begin (eating, drinking).',
      category: 'Eating & Drinking',
    ),
    const WazifaModel(
      id: 2,
      title: 'Dua If One Forgets Before Eating',
      arabicText: 'بِسْمِ اللهِ أَوَّلَهُ وَآخِرَهُ',
      pronunciation: 'Bismillahi Awwalahu Wa Aakhirahu',
      translation: 'In the name of Allah in its beginning and end.',
      category: 'Eating & Drinking',
    ),
    const WazifaModel(
      id: 3,
      title: 'Dua After Eating',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مِنَ الْمُسْلِمِينَ',
      pronunciation: 'Alhamdu Lillahil Lazi Aat\'aamana Wasakana Wa Ja\'aalana Minal Muslimeen',
      translation: 'All praise belongs to Allah, who fed us and quenched our thirst and made us Muslims.',
      category: 'Eating & Drinking',
    ),
    const WazifaModel(
      id: 4,
      title: 'Dua After Drinking Milk',
      arabicText: 'اَللّٰهُمَّ بَارِكْ لَنَا فِيهِ وَزِدْنَا مِنْهُ',
      pronunciation: 'Allahumma Baarik Lanaa Feehi Wa Zidnaa Minhu',
      translation: 'O Allah, grant us blessing in it and give us more of it.',
      category: 'Eating & Drinking',
    ),

    // ── Sleeping ──
    const WazifaModel(
      id: 5,
      title: 'Dua Before Sleeping',
      arabicText: 'اَللّٰهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا',
      pronunciation: 'Allahumma Bismika Amootu Wa Ahyaa',
      translation: 'O Allah, by Your name I live and die.',
      category: 'Sleeping',
    ),
    const WazifaModel(
      id: 6,
      title: 'Dua After Waking Up',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      pronunciation: 'Alhamdu Lillahil Lazi Ahyanaa Ba\'da Maa Amaatanaa Wa Ilaihin Nushoor',
      translation: 'All praise belongs to Allah who gave us life after dying, and unto Him is the resurrection.',
      category: 'Sleeping',
    ),

    // ── Home & Toilet ──
    const WazifaModel(
      id: 7,
      title: 'Dua Before Entering Toilet',
      arabicText: 'اَللّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
      pronunciation: 'Allahumma Innee A\'oozu Bika Minal Kubuthi Wal Khabaa\'ith',
      translation: 'O Allah, I seek refuge in You from the bad male and female evil (Jinns).',
      category: 'Home & Toilet',
    ),
    const WazifaModel(
      id: 8,
      title: 'Dua After Coming Out of Toilet',
      arabicText: 'غُفْرَانَكَ الْحَمْدُ لِلَّهِ الَّذِي أَذْهَبَ عَنِّي الْأَذَى وَعَافَانِي',
      pronunciation: 'Ghufraanaka Alhamdu Lillahil Lazi Azhaba Annil Azaa Wa Aafaanee',
      translation: '(O Allah) I seek forgiveness and pardon from You. All praise be to Allah, who removed the difficulty from me and gave me ease.',
      category: 'Home & Toilet',
    ),
    const WazifaModel(
      id: 9,
      title: 'Dua Before Leaving Home',
      arabicText: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      pronunciation: 'Bismillah, Tawakkaltu Alal Laahi Wa Laa Hawla Wa Laa Quwwata Illaa Billaah',
      translation: 'In the name of Allah, I place my trust in Allah and there is no might nor power except with Allah.',
      category: 'Home & Toilet',
    ),
    const WazifaModel(
      id: 10,
      title: 'Dua Before Entering Home',
      arabicText: 'اَللّٰهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَوْلِجِ وَخَيْرَ الْمَخْرَجِ بِسْمِ اللَّهِ وَلِجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
      pronunciation: 'Allahumma Innee As\'aluka Khairal Maulaji Wa Khairal Makhraji, Bismillahi Walajnaa Wa Alal Laahi Rabbinā Tawakkalnaa',
      translation: 'O Allah, I ask You for a good entry and a good exit. We take Allah\'s name to enter and to exit and rely on Him who is our Lord.',
      category: 'Home & Toilet',
    ),

    // ── Travel ──
    const WazifaModel(
      id: 11,
      title: 'Dua Before Travelling',
      arabicText: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      pronunciation: 'Subhaanal Lazi Sakh-Khara Lanaa Haazaa Wa Maa Kunnaa Lahu Muqrineena Wa Innaa Ilaa Rabbinā La Munqaliboon',
      translation: 'Glory to Him who has brought this (vehicle) under our control, though we were unable to control it, and indeed, we are to return to Him.',
      category: 'Travel',
    ),
    const WazifaModel(
      id: 12,
      title: 'Dua When Entering a Marketplace',
      arabicText: 'لَا إِلَهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ ، يُحْيِي وَيُمِيتُ وَهُوَ حَيٌّ لَا يَمُوتُ ، بِيَدِهِ الْخَيْرُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      pronunciation: 'Laa Ilaaha Illal Laahu Wahdahu Laa Shareeka Lah, Lahul Mulku Wa Lahul Hamdu, Yuhyee Wa Yumeetu Wa Huwa Haiyun Laa Yamootu, Biyadihil Khairu Wa Huwa Alaa Kulli Shai\'in Qadeer',
      translation: 'None has the right to be worshipped except Allah, alone, without partner, to Him belongs all sovereignty and praise. He gives life and causes death, and He is living and does not die. In His hand is all good and He is Omnipotent over all things.',
      category: 'Travel',
    ),

    // ── Masjid ──
    const WazifaModel(
      id: 13,
      title: 'Dua When Entering the Mosque',
      arabicText: 'اَللّٰهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      pronunciation: 'Allahumm-ftah Lee Abwaaba Rahmatik',
      translation: 'O Allah, open the gates of Your mercy for me.',
      category: 'Masjid',
    ),
    const WazifaModel(
      id: 14,
      title: 'Dua When Leaving the Masjid',
      arabicText: 'اَللّٰهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      pronunciation: 'Allahumma Innee As\'aluka Min Fadlik',
      translation: 'O Allah, I ask You from Your favour.',
      category: 'Masjid',
    ),

    // ── Clothing & Daily ──
    const WazifaModel(
      id: 15,
      title: 'Dua When Looking in the Mirror',
      arabicText: 'اَللّٰهُمَّ كَمَا أَنْتَ حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
      pronunciation: 'Allahumma Kamaa Hasanta Khalqi Fassin Khuluqee',
      translation: 'O Allah, as You have given me a good physical form, so also favour me with good morals and manners.',
      category: 'Clothing & Daily',
    ),
    const WazifaModel(
      id: 16,
      title: 'Dua When in Difficulty',
      arabicText: 'اَللّٰهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا ، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا',
      pronunciation: 'Allahumma Laa Sahla Illaa Maa Ja\'altahu Sahlan, Wa Anta Taj\'alul Hazna Izaa Shi\'ta Sahlan',
      translation: 'O Allah, there is no ease except in that which You have made easy, and You make the difficulty, if You wish, easy.',
      category: 'Clothing & Daily',
    ),
    const WazifaModel(
      id: 17,
      title: 'Dua When Seeing Someone in Difficulty',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي مِمَّا ابْتَلَاكَ بِهِ وَفَضَّلَنِي عَلَى كَثِيرٍ مِمَّنْ خَلَقَ تَفْضِيلًا',
      pronunciation: 'Alhamdu Lillahil Lazi Aafaanee Mim-Mabtalaka Bihi Wa Faddalanee Alaa Kaseerin Mim Man Khalaqa Tafdeelaa',
      translation: 'All praise belongs to Allah who has saved me from such a condition which is afflicted on you and favoured me over many of His creations.',
      category: 'Clothing & Daily',
    ),
    const WazifaModel(
      id: 18,
      title: 'Dua When Changing Dress',
      arabicText: 'بِسْمِ الله',
      pronunciation: 'Bismillah',
      translation: 'In the name of Allah.',
      category: 'Clothing & Daily',
    ),
    const WazifaModel(
      id: 19,
      title: 'Dua When Wearing Clothes',
      arabicText: 'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      pronunciation: 'Alhamdu Lillahil Lazi Kasaanee Haazas-Sawba Wa Razaqaneehi Min Ghairi Hawlin Minnee Wa Laa Quwwah',
      translation: 'All praise belongs to Allah who has clothed me with this garment and provided it for me, with no power nor might from myself.',
      category: 'Clothing & Daily',
    ),
    const WazifaModel(
      id: 20,
      title: 'Dua When Wearing New Clothes',
      arabicText: 'اَللّٰهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ ، أَسْأَلُكَ مِنْ خَيْرِهِ وَخَيْرِ مَا صُنِعَ لَهُ ، وَأَعُوذُ بِكَ مِنْ شَرِّهِ وَشَرِّ مَا صُنِعَ لَهُ',
      pronunciation: 'Allahumma Lakal Hamdu Anta Kasawtaneehee, As\'aluka Min Khairihi Wa Khairi Maa Suni\'a Lahu, Wa A\'oozu Bika Min Sharrihi Wa Sharri Maa Suni\'a Lahu',
      translation: 'O Allah, all praise is to You, just as You have dressed me, I ask You for the good of it and the good for which it was made, and I seek refuge with You from the evil of it and the evil for which it was made.',
      category: 'Clothing & Daily',
    ),
  ];
}
