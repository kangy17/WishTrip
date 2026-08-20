import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/place.dart';
import '../services/auth_storage.dart';

import 'package:path_provider/path_provider.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wishtrip.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
        final docDir = await getApplicationDocumentsDirectory();

    if (await databaseExists(path)) {
      try {
        final db = await openDatabase(path);
        final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM places'));
        if (count == 0) {
          await db.close();
          await deleteDatabase(path);
        } else {
          return db;
        }
      } catch (e) {
        await deleteDatabase(path);
      }
    }

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE places (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        location TEXT,
        description TEXT,
        image TEXT,
        country TEXT
      )
    ''');
        await _fillInitialData(db); 

    await db.execute('''
      CREATE TABLE hotels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT UNIQUE,
        city TEXT,
        country TEXT,
        main_photo TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE hotel_photos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hotel_id INTEGER,
        photo TEXT,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id)
      )
    ''');

    await _insertInitialHotels(db);
    await _insertHotelPhotos(db);
  }

  Future<void> _fillInitialData(Database db) async {

    // ---------- США ----------
    await _insertCountry(db, '🇺🇸 США', [
      {
        'title': 'Центральный парк',
        'location': 'Нью-Йорк',
        'description': 'Огромный парк в центре Манхэттена.',
        'image': 'assets/images/central_park.jpg'
      },
      {
        'title': 'Гранд-Каньон',
        'location': 'Аризона',
        'description': 'Один из самых известных природных парков в мире.',
        'image': 'assets/images/grand_canyon.jpg'
      },
      {
        'title': 'Пляж Малибу',
        'location': 'Лос-Анджелес',
        'description': 'Знаменитый пляж с серфингом и видом на Тихий океан.',
        'image': 'assets/images/malibu_beach.jpg'
      },
      {
        'title': 'Диснейуорлд',
        'location': 'Орландо, Флорида',
        'description': 'Самый большой парк развлечений Disney в мире.',
        'image': 'assets/images/disney_world.jpg'
      },
      {
        'title': 'Салем',
        'location': 'Массачусетс',
        'description': 'Исторический город, известный процессами над ведьмами.',
        'image': 'assets/images/salem.jpg'
      },
      {
        'title': 'Мертл-Бич',
        'location': 'Южная Каролина',
        'description': 'Курортный город с парками аттракционов и пляжами.',
        'image': 'assets/images/myrtle_beach.jpg'
      },

  {
    'title': 'Чайна-таун',
    'location': 'Нью-Йорк',
    'description': 'Яркий квартал с китайской кухней, рынками и уникальной атмосферой.',
    'image': 'assets/images/chinatown_ny.jpg'
  },
  {
    'title': 'Ниагарский водопад',
    'location': 'Нью-Йорк',
    'description': 'Один из самых мощных и впечатляющих водопадов мира.',
    'image': 'assets/images/niagara_falls.jpg'
  },
  {
    'title': 'Брайтон-Бич',
    'location': 'Нью-Йорк',
    'description': 'Пляжный район с сильным русскоязычным колоритом.',
    'image': 'assets/images/brighton_beach.jpg'
  },
  {
    'title': 'Таймс-Сквер',
    'location': 'Нью-Йорк',
    'description': 'Яркий центр Манхэттена с гигантскими экранами и ночной жизнью.',
    'image': 'assets/images/times_square.jpg'
  },
  {
    'title': 'Бруклинский мост',
    'location': 'Нью-Йорк',
    'description': 'Знаменитый подвесной мост, соединяющий Манхэттен и Бруклин.',
    'image': 'assets/images/brooklyn_bridge.jpg'
  },
  {
    'title': 'Музей Соломона Гуггенхайма',
    'location': 'Нью-Йорк',
    'description': 'Икона современного искусства и архитектуры Фрэнка Ллойда Райта.',
    'image': 'assets/images/guggenheim_museum.jpg'
  },
  {
    'title': 'Эмпайр Стейт Билдинг',
    'location': 'Нью-Йорк',
    'description': 'Легендарный небоскрёб с панорамной смотровой площадкой.',
    'image': 'assets/images/empire_state.jpg'
  },
  {
    'title': 'La Noxe',
    'location': 'Нью-Йорк',
    'description': 'Секретный бар в метро с атмосферой скрытого локального клуба.',
    'image': 'assets/images/la_noxe.jpg'
  },

  {
    'title': 'Голливуд и Аллея звезд',
    'location': 'Лос-Анджелес',
    'description': 'Знаменитая улица со звездами и культурой кино.',
    'image': 'assets/images/hollywood_stars.jpg'
  },

  {
    'title': 'Майами-Бич',
    'location': 'Флорида',
    'description': 'Знаменитые пляжи, ночная жизнь и арт-деко архитектура.',
    'image': 'assets/images/miami_beach.jpg'
  },

  {
    'title': 'Фонтаны Белладжио',
    'location': 'Лас-Вегас',
    'description': 'Огромное водное шоу возле отеля Bellagio.',
    'image': 'assets/images/bellagio_fountains.jpg'
  },
  {
    'title': 'Аквариум Shark Reef',
    'location': 'Лас-Вегас',
    'description': 'Большой морской аквариум в отеле Mandalay Bay.',
    'image': 'assets/images/shark_reef.jpg'
  },
  {
    'title': 'Heart Attack Grill',
    'location': 'Лас-Вегас',
    'description': 'Известный ресторан с экстремальным фастфудом и шоу-подачей.',
    'image': 'assets/images/heart_attack_grill.jpg'
  },

  {
    'title': 'Йеллоустонский национальный парк',
    'location': 'Вайоминг',
    'description': 'Первый национальный парк США с гейзерами и уникальной природой.',
    'image': 'assets/images/yellowstone.jpg'
  },

  {
    'title': 'Мост «Золотые ворота»',
    'location': 'Сан-Франциско',
    'description': 'Один из самых узнаваемых мостов мира, символ города.',
    'image': 'assets/images/golden_gate.jpg'
  },

  {
    'title': 'Публичная библиотека',
    'location': 'Сиэтл',
    'description': 'Современное архитектурное здание и культурный центр города.',
    'image': 'assets/images/seattle_library.jpg'
  },

  {
    'title': 'Гавайские острова',
    'location': 'Гавайи',
    'description': 'Цепь тропических островов с вулканами и пляжами.',
    'image': 'assets/images/hawaii_islands.jpg'
  },

  {
    'title': 'Долина Скагит',
    'location': 'Вашингтон',
    'description': 'Известна полями тюльпанов и живописными ландшафтами.',
    'image': 'assets/images/skagit_valley.jpg'
  },

  {
    'title': 'Clink',
    'location': 'Бостон',
    'description': 'Ресторан в бывшей тюрьме с оригинальной атмосферой.',
    'image': 'assets/images/clink_boston.jpg'
  },

    ]);

    // ---------- Казахстан ----------
    await _insertCountry(db, '🇰🇿 Казахстан', [
      {
        'title': 'Байтерек',
        'location': 'Астана',
        'description': 'Символ столицы Казахстана с обзорной площадкой.',
        'image': 'assets/images/baiterek.jpg'
      },
      {
        'title': 'Чарынский каньон',
        'location': 'Алматинская область',
        'description': 'Живописный каньон, сравнимый с Гранд-Каньоном.',
        'image': 'assets/images/sharyn_canyon.jpg'
      },
      {
        'title': 'Озеро Алаколь',
        'location': 'ВКО',
        'description': 'Соленое озеро, известное лечебными свойствами воды.',
        'image': 'assets/images/alakol_lake.jpg'
      },
      {
        'title': 'Рахмановские ключи',
        'location': 'ВКО',
        'description': 'Горный курорт с горячими источниками.',
        'image': 'assets/images/rakhmanovskie_keys.jpg'
      },
      {
        'title': 'Вознесенский кафедральный собор',
        'location': 'Алматы',
        'description': 'Православный собор из дерева, переживший землетрясения.',
        'image': 'assets/images/voznesensky_cathedral.jpg'
      },

  {
    'title': 'ТРЦ «Хан Шатыр»',
    'location': 'Астана',
    'description': 'Уникальный торгово-развлекательный центр в виде гигантской юрты.',
    'image': 'assets/images/han_shatyr.jpg'
  },
  {
    'title': 'Конгресс-центр ЭКСПО',
    'location': 'Астана',
    'description': 'Современный выставочный и деловой комплекс на территории ЭКСПО.',
    'image': 'assets/images/expo_congress_center.jpg'
  },
  {
    'title': 'Дворец независимости',
    'location': 'Астана',
    'description': 'Архитектурный комплекс, используемый для государственных мероприятий.',
    'image': 'assets/images/palace_of_independence.jpg'
  },
  {
    'title': 'Национальный музей Республики Казахстан',
    'location': 'Астана',
    'description': 'Крупнейший музей страны с обширной исторической экспозицией.',
    'image': 'assets/images/national_museum_kz.jpg'
  },
  {
    'title': 'Atabar Speakeasy Bar',
    'location': 'Астана',
    'description': 'Секретный бар в стиле speakeasy с атмосферой закрытого клуба.',
    'image': 'assets/images/atabar.jpg'
  },
  {
    'title': 'Вращающийся ресторан Revolving',
    'location': 'Астана',
    'description': 'Панорамный ресторан, медленно вращающийся вокруг своей оси.',
    'image': 'assets/images/revolving_restaurant.jpg'
  },
  {
    'title': 'Ailand',
    'location': 'Астана',
    'description': 'Развлекательный комплекс с океанариумом и водными аттракционами.',
    'image': 'assets/images/ailand.jpg'
  },

  {
    'title': 'Парк Кок Тобе',
    'location': 'Алматы',
    'description': 'Горный парк с канатной дорогой и видом на весь город.',
    'image': 'assets/images/kok_tobe.jpg'
  },
  {
    'title': 'Зелёный базар',
    'location': 'Алматы',
    'description': 'Один из старейших рынков города с национальными продуктами.',
    'image': 'assets/images/green_bazaar.jpg'
  },
  {
    'title': 'Neon eSports Bar & Gaming',
    'location': 'Алматы',
    'description': 'Киберспортивный бар с игровыми зонами и неоновой атмосферой.',
    'image': 'assets/images/neon_esports.jpg'
  },
  {
    'title': 'Solo CatCafe',
    'location': 'Алматы',
    'description': 'Котокафе, где гости общаются с пушистыми питомцами.',
    'image': 'assets/images/solo_catcafe.jpg'
  },

  {
    'title': 'Городище Отрар',
    'location': 'Туркестанская область',
    'description': 'Древний город, известный как один из центров Великого шёлкового пути.',
    'image': 'assets/images/otrar.jpg'
  },

  {
    'title': 'Карагие-Каракольский заказник',
    'location': 'Мангистауская область',
    'description': 'Природный заповедный регион с солёным озером и уникальными пейзажами.',
    'image': 'assets/images/karagie_karakol.jpg'
  },
    ]);

    // ---------- Япония ----------
    await _insertCountry(db, '🇯🇵 Япония', [
      {
        'title': 'Фудзияма',
        'location': 'Хонсю',
        'description': 'Священная гора и символ Японии.',
        'image': 'assets/images/fuji.jpg'
      },
      {
        'title': 'Сибуя Кроссинг',
        'location': 'Токио',
        'description': 'Самый оживленный перекресток в мире.',
        'image': 'assets/images/shibuya.jpg'
      },
      {
        'title': 'Акихабара',
        'location': 'Токио',
        'description':
            'Район, известный как столица аниме, манги и электроники. Здесь полно магазинов, игровых центров и кафе с уникальной атмосферой.',
        'image': 'assets/images/akihabara.jpg'
      },
      {
        'title': 'Парк цветов Асикага',
        'location': 'Тотиги',
        'description': 'Известен своим туннелем из глициний.',
        'image': 'assets/images/ashikaga_flower_park.jpg'
      },
      {
        'title': 'Окинава',
        'location': 'Окинава',
        'description': 'Острова с пляжами, коралловыми рифами и уникальной культурой.',
        'image': 'assets/images/okinawa.jpg'
      },
      {
        'title': 'Бамбуковая роща Арасияма',
        'location': 'Киото',
        'description': 'Живописная бамбуковая аллея.',
        'image': 'assets/images/arashiyama_bamboo.jpg'
      },
      {
        'title': 'Национальный парк Хитачи',
        'location': 'Ибараки',
        'description': 'Поле немофилы и сезонных цветов.',
        'image': 'assets/images/hitachi_park.jpg'
      },
      {
        'title': 'Район Гиндза',
        'location': 'Токио',
        'description': 'Элитный район магазинов и ресторанов.',
        'image': 'assets/images/ginza.jpg'
      },
      {
        'title': 'Замок Осака',
        'location': 'Осака',
        'description': 'Историческая крепость с музеем и садами.',
        'image': 'assets/images/osaka_castle.jpg'
      },
      {
        'title': 'Диснейленд Токио',
        'location': 'Токио',
        'description': 'Первый парк Disney за пределами США.',
        'image': 'assets/images/disney_tokyo.jpg'
      },
      {
        'title': 'Yokohama Hakkeijima Sea Paradise',
        'location': 'Йокогама',
        'description': 'Аквариум и парк аттракционов на острове.',
        'image': 'assets/images/yokohama_sea_paradise.jpg'
      },

  {
    'title': 'Сиракаваго',
    'location': 'Хонсю',
    'description': 'Традиционная деревня с домами гассё-дзукури, включённая в список ЮНЕСКО.',
    'image': 'assets/images/shirakawago.jpg'
  },

  {
    'title': 'Мусорный остров',
    'location': 'Токио',
    'description': 'Искусственный остров Умихотару / Центральный волнолом, созданный из переработанных отходов.',
    'image': 'assets/images/tokyo_garbage_island.jpg'
  },
  {
    'title': 'Парк Уэно',
    'location': 'Токио',
    'description': 'Большой городской парк с музеями, храмами и знаменитой аллеей сакуры.',
    'image': 'assets/images/ueno_park.jpg'
  },
  {
    'title': 'Рыбный рынок Цукидзи',
    'location': 'Токио',
    'description': 'Известен свежими морепродуктами, уличной едой и рынком суши.',
    'image': 'assets/images/tsukiji_market.jpg'
  },
  {
    'title': 'Кафе Pokemon',
    'location': 'Токио',
    'description': 'Тематика по вселенной Pokemon с фирменными блюдами и атмосферой.',
    'image': 'assets/images/pokemon_cafe.jpg'
  },
  {
    'title': '2D Cafe',
    'location': 'Токио',
    'description': 'Кафе, оформленное как нарисованный мир в стиле манги.',
    'image': 'assets/images/2d_cafe_tokyo.jpg'
  },

  {
    'title': 'Золотой павильон',
    'location': 'Киото',
    'description': 'Кинкакудзи — один из самых известных храмов Японии, покрытый золотой фольгой.',
    'image': 'assets/images/kinkakuji.jpg'
  },

  {
    'title': 'Дотонбори',
    'location': 'Осака',
    'description': 'Яркий район у канала с неоном, ресторанами и улицей развлечений.',
    'image': 'assets/images/dotonbori.jpg'
  },

  {
    'title': 'Голубой пруд',
    'location': 'Хоккайдо',
    'description': 'Сюрреалистический пруд возле Бией, известный ярко-голубой водой.',
    'image': 'assets/images/blue_pond_hokkaido.jpg'
  },
    ]);

    // ---------- Румыния ----------
    await _insertCountry(db, '🇷🇴 Румыния', [
      {
        'title': 'Замок Бран',
        'location': 'Брашов',
        'description': 'Легендарный замок, часто ассоциируемый с графом Дракулой.',
        'image': 'assets/images/bran_castle.jpg'
      },
      {
        'title': 'Замок Пелеш',
        'location': 'Синая',
        'description': 'Один из красивейших замков Европы в стиле неоренессанс.',
        'image': 'assets/images/peles_castle.jpg'
      },
      {
        'title': 'Замок Корвинов',
        'location': 'Хунедоара',
        'description': 'Средневековый замок с готической архитектурой.',
        'image': 'assets/images/corvin_castle.jpg'
      },
      {
        'title': 'Сигишоара',
        'location': 'Трансильвания',
        'description': 'Средневековый город-крепость, родина Влада Цепеша.',
        'image': 'assets/images/sighisoara.jpg'
      },
      {
        'title': 'Сибиу',
        'location': 'Трансильвания',
        'description': 'Очаровательный город с немецкой архитектурой.',
        'image': 'assets/images/sibiu.jpg'
      },
      {
        'title': 'Трансфэгэрашское шоссе',
        'location': 'Карпаты',
        'description': 'Одна из самых живописных дорог в Европе.',
        'image': 'assets/images/transfagarasan.jpg'
      },
      {
        'title': 'Весёлое кладбище',
        'location': 'Сапанта',
        'description': 'Кладбище с яркими надгробиями и ироничными надписями.',
        'image': 'assets/images/merry_cemetery.jpg'
      },
      
      {
        'title': 'Дино-Парк Раснов',
        'location': 'Рышнов',
        'description': 'Семейный парк с моделями динозавров в натуральную величину.',
        'image': 'assets/images/dino_park_rasnov.jpg'
      },

  {
    'title': 'Чёрная церковь',
    'location': 'Брашов',
    'description': 'Готический лютеранский собор XV века, крупнейший в Юго-Восточной Европе.',
    'image': 'assets/images/black_church.jpg'
  },

  {
    'title': 'Музей фармацевтики в Сибиу',
    'location': 'Трансильвания',
    'description': 'Один из старейших аптечных музеев Европы, расположенный в бывшей аптеке.',
    'image': 'assets/images/sibiu_pharmacy_museum.jpg'
  },
  {
    'title': 'Лес Хойя-Бачу',
    'location': 'Трансильвания',
    'description': 'Таинственный лес, известный аномальными явлениями и легендами.',
    'image': 'assets/images/hoia_baciu_forest.jpg'
  },

  {
    'title': 'Деревенский музей',
    'location': 'Бухарест',
    'description': 'Этнографический музей под открытым небом с традиционными домами со всей страны.',
    'image': 'assets/images/village_museum_bucharest.jpg'
  },
  {
    'title': 'Ботанический сад Димитрие Брандза',
    'location': 'Бухарест',
    'description': 'Крупный ботанический сад с теплицами и редкими растениями.',
    'image': 'assets/images/bucharest_botanical_garden.jpg'
  },
  {
    'title': 'Парк Хэрэстрэу',
    'location': 'Бухарест',
    'description': 'Большой городской парк вокруг озера с музеями, кафе и прогулочными зонами.',
    'image': 'assets/images/herastrau_park.jpg'
  },
  {
    'title': 'Маленький Париж',
    'location': 'Бухарест',
    'description': 'Исторический центр с архитектурой начала XX века, напоминающей Париж.',
    'image': 'assets/images/little_paris_bucharest.jpg'
  },
  {
    'title': 'Музей китча',
    'location': 'Бухарест',
    'description': 'Необычный музей, посвящённый румынской поп-культуре и китчу.',
    'image': 'assets/images/kitsch_museum.jpg'
  },

  // --- Жудец Бузэу ---
  {
    'title': 'Грязевые вулканы Берга',
    'location': 'Бузэу',
    'description': 'Редкое природное явление — вулканы, извергающие жидкую грязь.',
    'image': 'assets/images/bergas_mud_volcanoes.jpg'
  },
 
  {
    'title': 'Тюрьма Дофтана',
    'location': 'Прахова',
    'description': 'Старая политическая тюрьма, известная своей мрачной историей.',
    'image': 'assets/images/Doftana_Prison.jpg'
  },

  {
    'title': 'Озеро Святой Анны',
    'location': 'Харгита',
    'description': 'Единственное вулканическое озеро в Румынии с кристально чистой водой.',
    'image': 'assets/images/lake_sfanta_ana.jpg'
  },
    ]);

    // ---------- Франция ----------
    await _insertCountry(db, '🇫🇷 Франция', [
      {
        'title': 'Эйфелева башня',
        'location': 'Париж',
        'description': 'Главный символ Франции и самая узнаваемая башня мира.',
        'image': 'assets/images/eiffel_tower.jpg'
      },
      {
        'title': 'Лазурный берег',
        'location': 'Канны',
        'description': 'Популярный курортный регион Средиземного моря.',
        'image': 'assets/images/french_riviera.jpg'
      },
      {
        'title': 'Триумфальная арка',
        'location': 'Париж',
        'description': 'Монумент в честь побед армии Наполеона.',
        'image': 'assets/images/arc_de_triomphe.jpg'
      },
      {
        'title': 'Парижский Диснейленд',
        'location': 'Париж',
        'description': 'Европейский парк Disney для всей семьи.',
        'image': 'assets/images/disneyland_paris.jpg'
      },
      {
        'title': 'Район Маре',
        'location': 'Париж',
        'description': 'Исторический район с узкими улочками и модными кафе.',
        'image': 'assets/images/marais.jpg'
      },
      {
        'title': 'Лавандовые поля',
        'location': 'Прованс',
        'description': 'Знаменитые фиолетовые поля лаванды в июле.',
        'image': 'assets/images/provence_lavender.jpg'
      },
      {
        'title': 'Долина Луары',
        'location': 'Центр Франции',
        'description': 'Регион с замками эпохи Ренессанса.',
        'image': 'assets/images/loire_valley.jpg'
      },
      {
        'title': 'Музей вина',
        'location': 'Бон',
        'description': 'Экспозиция о виноделии и дегустации вин.',
        'image': 'assets/images/wine_museum_beaune.jpg'
      },
      {
        'title': 'Парк Пюи-дю-Фу',
        'location': 'Вандея',
        'description': 'Тематический парк с историческими шоу и реконструкциями.',
        'image': 'assets/images/puy_du_fou.jpg'
      },

  {
    'title': 'Лувр',
    'location': 'Париж',
    'description': 'Один из крупнейших музеев мира, дом Моны Лизы.',
    'image': 'assets/images/louvre.jpg'
  },
  {
    'title': 'Версальский дворец',
    'location': 'Париж',
    'description': 'Роскошный дворцово-парковый комплекс французских королей.',
    'image': 'assets/images/versailles_palace.jpg'
  },
  {
    'title': 'Елисейские поля',
    'location': 'Париж',
    'description': 'Знаменитый проспект от Триумфальной арки до площади Согласия.',
    'image': 'assets/images/champs_elysees.jpg'
  },
  {
    'title': 'Bustronome',
    'location': 'Париж',
    'description': 'Гастрономический тур в ресторане-автобусе с панорамными видами.',
    'image': 'assets/images/bustronome.jpg'
  },
  {
    'title': 'Le Wagon Bleu',
    'location': 'Париж',
    'description': 'Ресторан в интерьере старинного поезда с атмосферой путешествий.',
    'image': 'assets/images/le_wagon_bleu.jpg'
  },

  {
    'title': 'Вердонское ущелье',
    'location': 'Прованс',
    'description': 'Глубокий каньон с бирюзовой рекой, один из самых красивых в Европе.',
    'image': 'assets/images/verdon_gorge.jpg'
  },

  {
    'title': 'Старый город Каркассон',
    'location': 'Окситания',
    'description': 'Средневековая крепость с башнями и крепостными стенами.',
    'image': 'assets/images/carcassonne_old_city.jpg'
  },

  {
    'title': 'Замок Иф',
    'location': 'Марсель',
    'description': 'Крепость на острове, прославленная романом «Граф Монте-Кристо».',
    'image': 'assets/images/chateau_dif.jpg'
  },

  {
    'title': 'Анси',
    'location': 'Овернь — Рона — Альпы',
    'description': 'Живописный город с каналами и кристально чистым озером.',
    'image': 'assets/images/annecy.jpg'
  },

  {
    'title': 'Английская набережная',
    'location': 'Ницца',
    'description': 'Знаменитая приморская набережная вдоль Лазурного берега.',
    'image': 'assets/images/promenade_des_anglais.jpg'
  },
    ]);

    // ---------- Италия ----------
await _insertCountry(db, '🇮🇹 Италия', [
  {
    'title': 'Ватикан',
    'location': 'Рим',
    'description': 'Независимое государство с собором Святого Петра и музеями Ватикана.',
    'image': 'assets/images/vatican.jpg'
  },
  {
    'title': 'Колизей',
    'location': 'Рим',
    'description': 'Древний амфитеатр — символ Римской империи.',
    'image': 'assets/images/colosseum.jpg'
  },
  {
    'title': 'Сикстинская капелла',
    'location': 'Рим',
    'description': 'Знаменита фресками Микеланджело и потолком эпохи Возрождения.',
    'image': 'assets/images/sistine_chapel.jpg'
  },
  {
    'title': 'Ice Club',
    'location': 'Рим',
    'description': 'Бар, полностью сделанный изо льда, с температурой ниже нуля.',
    'image': 'assets/images/ice_club_rome.jpg'
  },
  {
    'title': 'AVALON PUB',
    'location': 'Рим',
    'description': 'Популярный паб с крафтовым пивом и живой атмосферой.',
    'image': 'assets/images/avalon_pub.jpg'
  },

  {
    'title': 'Миланский собор',
    'location': 'Милан',
    'description': 'Готический собор Дуомо — один из крупнейших в Европе.',
    'image': 'assets/images/milan_cathedral.jpg'
  },
  {
    'title': 'Замок Сфорца',
    'location': 'Милан',
    'description': 'Средневековый замок и музейный комплекс.',
    'image': 'assets/images/sforza_castle.jpg'
  },
  {
    'title': 'The Stage',
    'location': 'Милан',
    'description': 'Современный бар с панорамным видом на город.',
    'image': 'assets/images/the_stage_milan.jpg'
  },

  {
    'title': 'Вилла д’Эсте',
    'location': 'Тиволи',
    'description': 'Дворцово-парковый ансамбль с легендарными фонтанами.',
    'image': 'assets/images/villa_d_este.jpg'
  },

  {
    'title': 'Галерея Уффици',
    'location': 'Флоренция',
    'description': 'Один из важнейших художественных музеев мира.',
    'image': 'assets/images/uffizi_gallery.jpg'
  },
  {
    'title': 'Санта-Мария-дель-Фьоре',
    'location': 'Флоренция',
    'description': 'Кафедральный собор с куполом Брунеллески.',
    'image': 'assets/images/florence_cathedral.jpg'
  },

  {
    'title': 'Гранд-канал',
    'location': 'Венеция',
    'description': 'Главная водная артерия города с дворцами и гондолами.',
    'image': 'assets/images/grand_canal.jpg'
  },
  {
    'title': 'Собор Святого Марка',
    'location': 'Венеция',
    'description': 'Главный собор Венеции с византийской архитектурой.',
    'image': 'assets/images/st_marks_basilica.jpg'
  },

  {
    'title': 'Пизанская башня',
    'location': 'Пиза',
    'description': 'Знаменитая падающая колокольня.',
    'image': 'assets/images/leaning_tower_pisa.jpg'
  },

  {
    'title': 'Дом Джульетты',
    'location': 'Верона',
    'description': 'Легендарное место из истории Ромео и Джульетты.',
    'image': 'assets/images/juliets_house.jpg'
  },

  {
    'title': 'Сасси ди Матера',
    'location': 'Матера',
    'description': 'Древний пещерный город, высеченный в скале.',
    'image': 'assets/images/sassi_di_matera.jpg'
  },

  {
    'title': 'Голубой грот',
    'location': 'Капри',
    'description': 'Морская пещера с ярко-голубым свечением воды.',
    'image': 'assets/images/blue_grotto.jpg'
  },

  {
    'title': 'Колодец Святого Патрика',
    'location': 'Орвието',
    'description': 'Инженерное чудо XVI века с двойной винтовой лестницей.',
    'image': 'assets/images/st_patricks_well.jpg'
  },

  {
    'title': 'Чинкве-Терре',
    'location': 'Лигурия',
    'description': 'Пять живописных прибрежных деревень на скалах.',
    'image': 'assets/images/cinque_terre.jpg'
  },

  {
    'title': 'Grotta Palazzese Restaurant',
    'location': 'Полиньяно-а-Маре',
    'description': 'Ресторан в пещере над морем с уникальным видом.',
    'image': 'assets/images/grotta_palazzese.jpg'
  },
]);

// ---------- Германия ----------
await _insertCountry(db, '🇩🇪 Германия', [

  {
    'title': 'Кёльнский собор',
    'location': 'Кёльн',
    'description': 'Величественный готический собор, объект Всемирного наследия ЮНЕСКО.',
    'image': 'assets/images/cologne_cathedral.jpg'
  },

  {
    'title': 'Замок Нойшванштайн',
    'location': 'Баварские Альпы',
    'description': 'Сказочный замок, вдохновивший замки Disney.',
    'image': 'assets/images/neuschwanstein_castle.jpg'
  },

  {
    'title': 'Бранденбургские ворота',
    'location': 'Берлин',
    'description': 'Главный исторический символ Берлина и объединённой Германии.',
    'image': 'assets/images/brandenburg_gate.jpg'
  },
  {
    'title': 'Музейный остров Берлина',
    'location': 'Берлин',
    'description': 'Комплекс из пяти музеев, включённый в список ЮНЕСКО.',
    'image': 'assets/images/museum_island.jpg'
  },
  {
    'title': 'Берлинская стена',
    'location': 'Берлин',
    'description': 'Исторический памятник времён холодной войны.',
    'image': 'assets/images/berlin_wall.jpg'
  },
  {
    'title': 'Рейхстаг',
    'location': 'Берлин',
    'description': 'Здание парламента Германии со стеклянным куполом.',
    'image': 'assets/images/reichstag.jpg'
  },
  {
    'title': 'Tafelrunde',
    'location': 'Берлин',
    'description': 'Средневековый ресторан с исторической атмосферой и традиционной кухней.',
    'image': 'assets/images/tafelrunde.jpg'
  },
  {
    'title': 'SpreeArche',
    'location': 'Берлин',
    'description': 'Плавучий дом и арт-пространство на реке Шпрее.',
    'image': 'assets/images/spree_arche.jpg'
  },

  {
    'title': 'Чёрный лес',
    'location': 'Шварцвальд',
    'description': 'Горный регион с густыми лесами, озёрами и сказочными деревнями.',
    'image': 'assets/images/black_forest.jpg'
  },

  {
    'title': 'Октоберфест',
    'location': 'Мюнхен',
    'description': 'Крупнейший пивной фестиваль в мире.',
    'image': 'assets/images/oktoberfest.jpg'
  },

  {
    'title': 'Галерея старых мастеров',
    'location': 'Дрезден',
    'description': 'Одна из лучших коллекций европейской живописи.',
    'image': 'assets/images/old_masters_gallery.jpg'
  },
  {
    'title': 'Фрауэнкирхе',
    'location': 'Дрезден',
    'description': 'Знаменитая церковь в стиле барокко, восстановленная после войны.',
    'image': 'assets/images/frauenkirche_dresden.jpg'
  },
  {
    'title': 'Музей «Зелёные своды»',
    'location': 'Дрезден',
    'description': 'Сокровищница с уникальными ювелирными экспонатами.',
    'image': 'assets/images/green_vault.jpg'
  },

  {
    'title': 'Европа-парк',
    'location': 'Руст',
    'description': 'Один из крупнейших парков аттракционов в Европе.',
    'image': 'assets/images/europa_park.jpg'
  },

  {
    'title': 'Миниатюрная страна чудес',
    'location': 'Гамбург',
    'description': 'Самая большая в мире модель железной дороги.',
    'image': 'assets/images/miniatur_wunderland.jpg'
  },

  {
    'title': 'Магдебургский водный мост',
    'location': 'Магдебург',
    'description': 'Самый длинный судоходный водный мост в мире.',
    'image': 'assets/images/magdeburg_water_bridge.jpg'
  },

  {
    'title': 'Немецкий музей футбола',
    'location': 'Дортмунд',
    'description': 'Интерактивный музей, посвящённый истории немецкого футбола.',
    'image': 'assets/images/german_football_museum.jpg'
  },

  {
    'title': 'Королевские сады Герренхаузен',
    'location': 'Ганновер',
    'description': 'Барочные сады с фонтанами и оранжереями.',
    'image': 'assets/images/herrenhausen_gardens.jpg'
  },

  {
    'title': 'La Mer',
    'location': 'Нойвид',
    'description': 'Элегантный ресторан с морской кухней и изысканной подачей.',
    'image': 'assets/images/la_mer_neuwied.jpg'
  },
]);

// ---------- Испания ----------
await _insertCountry(db, '🇪🇸 Испания', [
  
  {
    'title': 'Национальный музей Прадо',
    'location': 'Мадрид',
    'description': 'Один из крупнейших художественных музеев мира с шедеврами Веласкеса и Гойи.',
    'image': 'assets/images/prado_museum.jpg'
  },
  {
    'title': 'Королевский дворец',
    'location': 'Мадрид',
    'description': 'Официальная резиденция испанских королей с роскошными интерьерами.',
    'image': 'assets/images/royal_palace_madrid.jpg'
  },
  {
    'title': 'Монастырь Эскориал',
    'location': 'Мадрид',
    'description': 'Грандиозный монастырь-дворец у подножия Сьерра-де-Гуадаррама.',
    'image': 'assets/images/el_escorial.jpg'
  },
  {
    'title': 'La Cueva del Lobo',
    'location': 'Мадрид',
    'description': 'Атмосферный бар с мистическим интерьером и авторскими напитками.',
    'image': 'assets/images/la_cueva_del_lobo.jpg'
  },
  {
    'title': 'Casa Botín',
    'location': 'Мадрид',
    'description': 'Старейший ресторан в мире, известный традиционной испанской кухней.',
    'image': 'assets/images/casa_botin.jpg'
  },

  {
    'title': 'Храм Святого Семейства',
    'location': 'Барселона',
    'description': 'Знаменитый собор Антонио Гауди — символ города.',
    'image': 'assets/images/sagrada_familia.jpg'
  },
  {
    'title': 'Парк Гуэля',
    'location': 'Барселона',
    'description': 'Яркий парк с мозаиками и панорамным видом на город.',
    'image': 'assets/images/park_guell.jpg'
  },
  {
    'title': 'Espai Sucre',
    'location': 'Барселона',
    'description': 'Первый в мире ресторан, посвящённый исключительно десертам.',
    'image': 'assets/images/espai_sucre.jpg'
  },

  {
    'title': 'Пещера Альтамира',
    'location': 'Сантандер',
    'description': 'Доисторическая пещера с древнейшими наскальными рисунками.',
    'image': 'assets/images/altamira_cave.jpg'
  },

  {
    'title': 'Площадь Испании',
    'location': 'Севилья',
    'description': 'Величественная площадь с каналами и мостами в стиле ренессанс.',
    'image': 'assets/images/plaza_de_espana.jpg'
  },
  {
    'title': 'Севильский Алькасар',
    'location': 'Севилья',
    'description': 'Королевский дворец в стиле мудехар с садами и двориками.',
    'image': 'assets/images/alcazar_seville.jpg'
  },

  {
    'title': 'El Diablo',
    'location': 'Лансароте',
    'description': 'Ресторан в национальном парке Тиманфайя, где еду готовят на вулканическом жаре.',
    'image': 'assets/images/el_diablo_lanzarote.jpg'
  },

  {
    'title': 'Коста-Брава',
    'location': 'Каталония',
    'description': 'Живописное побережье с бухтами, скалами и лазурным морем.',
    'image': 'assets/images/costa_brava.jpg'
  },

  {
    'title': 'Пляж Ла-Конча',
    'location': 'Сан-Себастьян',
    'description': 'Один из самых красивых городских пляжей Европы.',
    'image': 'assets/images/la_concha_beach.jpg'
  },

  {
    'title': 'Мескита',
    'location': 'Кордова',
    'description': 'Уникальный собор-мечеть — шедевр исламской архитектуры.',
    'image': 'assets/images/mezquita_cordoba.jpg'
  },

  {
    'title': 'Лоро-парк',
    'location': 'Пуэрто-де-ла-Крус',
    'description': 'Знаменитый зоопарк и парк развлечений на Тенерифе.',
    'image': 'assets/images/loro_parque.jpg'
  },

  {
    'title': 'Альгамбра',
    'location': 'Гранада',
    'description': 'Дворцово-крепостной комплекс мавританской эпохи.',
    'image': 'assets/images/alhambra.jpg'
  },

  {
    'title': 'Виноградники Ла-Риохи',
    'location': 'Ла-Риоха',
    'description': 'Известный винодельческий регион с традиционными бодегами.',
    'image': 'assets/images/la_rioja_vineyards.jpg'
  },

  {
    'title': 'Бургосский собор',
    'location': 'Бургос',
    'description': 'Величественный готический собор, объект Всемирного наследия ЮНЕСКО.',
    'image': 'assets/images/burgos_cathedral.jpg'
  },

  {
    'title': 'Submarino',
    'location': 'Валенсия',
    'description': 'Ресторан-аквариум с подводным интерьером и морской кухней.',
    'image': 'assets/images/submarino_valencia.jpg'
  },
]);

// ---------- Англия ----------
await _insertCountry(db, '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', [

  {
    'title': 'Ущелье Чеддер',
    'location': 'Сомерсет',
    'description': 'Известное известняковое ущелье с пещерами и живописными скалами.',
    'image': 'assets/images/cheddar_gorge.jpg'
  },

  {
    'title': 'Замок Корф',
    'location': 'Дорсет',
    'description': 'Руины средневекового замка на холме с панорамными видами.',
    'image': 'assets/images/corfe_castle.jpg'
  },
  {
    'title': 'Шефтсбери',
    'location': 'Дорсет',
    'description': 'Старинный город с культовой улицей Gold Hill.',
    'image': 'assets/images/shaftesbury.jpg'
  },

  {
    'title': 'Биг-Бен',
    'location': 'Лондон',
    'description': 'Знаменитая часовая башня и символ Великобритании.',
    'image': 'assets/images/big_ben.jpg'
  },
  {
    'title': 'Гайд-парк',
    'location': 'Лондон',
    'description': 'Один из крупнейших королевских парков Лондона.',
    'image': 'assets/images/hyde_park.jpg'
  },
  {
    'title': 'Стадион Уэмбли',
    'location': 'Лондон',
    'description': 'Главный футбольный стадион Англии и место крупных мероприятий.',
    'image': 'assets/images/wembley_stadium.jpg'
  },
  {
    'title': 'Музей мадам Тюссо',
    'location': 'Лондон',
    'description': 'Музей восковых фигур мировых знаменитостей.',
    'image': 'assets/images/madame_tussauds.jpg'
  },
  {
    'title': 'Национальная галерея',
    'location': 'Лондон',
    'description': 'Один из важнейших художественных музеев мира на Трафальгарской площади.',
    'image': 'assets/images/national_gallery_london.jpg'
  },

  {
    'title': 'Сент-Майклз-Маунт',
    'location': 'Корнуолл',
    'description': 'Остров с замком и монастырём, доступный во время отлива.',
    'image': 'assets/images/st_michaels_mount.jpg'
  },
  {
    'title': 'Кайнанс-Ков',
    'location': 'Корнуолл',
    'description': 'Живописная бухта с бирюзовой водой и скалами.',
    'image': 'assets/images/kynance_cove.jpg'
  },
  {
    'title': 'Проект Эдем',
    'location': 'Корнуолл',
    'description': 'Экологический парк с гигантскими биокуполами.',
    'image': 'assets/images/eden_project.jpg'
  },

  {
    'title': 'Уистманский лес',
    'location': 'Девон',
    'description': 'Мистический древний лес с покрытыми мхом камнями.',
    'image': 'assets/images/wistmans_wood.jpg'
  },

  {
    'title': 'Cotswold Lavender',
    'location': 'Котсуолдс',
    'description': 'Лавандовая ферма с ароматными полями и видами на холмы.',
    'image': 'assets/images/cotswold_lavender.jpg'
  },

  {
    'title': 'Водопад Хай Форс',
    'location': 'Дарем',
    'description': 'Самый высокий водопад Англии в живописной долине.',
    'image': 'assets/images/high_force_waterfall.jpg'
  },

  {
    'title': 'Белые скалы Дувра',
    'location': 'Кент',
    'description': 'Знаменитые меловые утёсы на побережье Ла-Манша.',
    'image': 'assets/images/white_cliffs_dover.jpg'
  },

  {
    'title': 'Стоунхендж',
    'location': 'Уилтшир',
    'description': 'Доисторический мегалитический памятник мирового значения.',
    'image': 'assets/images/stonehenge.jpg'
  },

  {
    'title': 'Стратфорд-апон-Эйвон',
    'location': 'Уорикшир',
    'description': 'Родной город Уильяма Шекспира.',
    'image': 'assets/images/stratford_upon_avon.jpg'
  },

  {
    'title': 'Юрское побережье',
    'location': 'Дорсет и Восточный Девон',
    'description': 'Побережье ЮНЕСКО с геологией возрастом более 185 млн лет.',
    'image': 'assets/images/jurassic_coast.jpg'
  },

  {
    'title': 'Озёрный край',
    'location': 'Камбрия',
    'description': 'Национальный парк с озёрами, горами и живописными деревнями.',
    'image': 'assets/images/lake_district.jpg'
  },

  {
    'title': 'Брайтон',
    'location': 'Восточный Суссекс',
    'description': 'Морской курорт с пирсом и оживлённой набережной.',
    'image': 'assets/images/brighton.jpg'
  },

  {
    'title': 'Залив Робин Гуда',
    'location': 'Северный Йоркшир',
    'description': 'Уютная рыбацкая деревня на побережье Северного моря.',
    'image': 'assets/images/robin_hoods_bay.jpg'
  },

  {
    'title': 'Шервудский лес',
    'location': 'Ноттингемшир',
    'description': 'Легендарный лес Робина Гуда с вековыми дубами.',
    'image': 'assets/images/sherwood_forest.jpg'
  },
]);

  }

  Future<void> _insertCountry(Database db, String country, List<Map<String, String>> places) async {
    for (var place in places) {
      await db.insert('places', {
        'title': place['title'],
        'location': place['location'],
        'description': place['description'],
        'image': place['image'],
        'country': country,
      });
    }
  }

  Future<List<String>> getAllCountries() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT DISTINCT country FROM places');
    return result.map((e) => e['country'] as String).toList();
  }

  Future<List<Place>> getPlacesByCountry(String country) async {
    final db = await instance.database;
    final result =
        await db.query('places', where: 'country = ?', whereArgs: [country]);
    return result.map((e) => Place.fromMap(e)).toList();
  }

  Future<void> _insertInitialHotels(Database db) async {
    List<Map<String, dynamic>> hotels = [
      // США
      {'title': 'Yachtsman Resort', 'city': 'Мертл-Бич', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/yachtsman.jpeg'},
      {'title': 'The Mark Hotel', 'city': 'Нью-Йорк', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/mark.jpeg'},
      {'title': 'Phantom Ranch', 'city': 'Аризона', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/phantomranch.jpeg'},
      {'title': 'Malibu Beach Inn', 'city': 'Лос-Анджелес', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/malibu.jpeg'},
      {'title': 'Disney`s Yacht Club Resort', 'city': 'Орландо', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/disney.jpeg'},
      {'title': 'The Merchant', 'city': 'Салем', 'country': '🇺🇸 США', 'main_photo': 'assets/hotels/salem.jpeg'},
      // Казахстан
      {'title': 'The Ritz-Carlton', 'city': 'Астана', 'country': '🇰🇿 Казахстан', 'main_photo': 'assets/hotels/astana.jpeg'},
      {'title': 'Чарын Визит-Центр', 'city': 'Алматинская область', 'country': '🇰🇿 Казахстан', 'main_photo': 'assets/hotels/charin.jpeg'},
      {'title': 'Alakol Resort', 'city': 'ВКО', 'country': '🇰🇿 Казахстан', 'main_photo': 'assets/hotels/alakol.jpeg'},
      {'title': 'Санаторий "Рахмановские Ключи"', 'city': 'ВКО', 'country': '🇰🇿 Казахстан', 'main_photo': 'assets/hotels/rahman.jpeg'},
      {'title': 'Renion Park Hotel', 'city': 'Алматы', 'country': '🇰🇿 Казахстан', 'main_photo': 'assets/hotels/almati.jpeg'},
      // Япония
      {'title': 'HOTEL SANKYO FUKUSHIMA', 'city': 'Хонсю', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/fuji.jpeg'},
      {'title': 'Shibuya Excel Hotel Tokyu', 'city': 'Токио', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/sibuya.jpeg'},
      {'title': 'Best Western Hotel Fino Tokyo Akihabara', 'city': 'Токио', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/akihabara.jpeg'},
      {'title': 'Route Inn Dai 2 Ashikaga Hotel', 'city': 'Тотиги', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/ashikaga.jpeg'},
      {'title': 'Okinawa Grand Mer Resort', 'city': 'Окинава', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/okinawa.jpeg'},
      {'title': 'Ranzan Hotel', 'city': 'Киото', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/kyoto.jpeg'},
      {'title': 'HOTEL THE LEBEN OSAKA', 'city': 'Осака', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/osaka.jpeg'},
      {'title': 'Tokyo Disney Celebration Hotel', 'city': 'Токио', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/disneytokyo.jpeg'},
      {'title': 'Yokohama Sakuragicho Washington Hotel', 'city': 'Йокогама', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/yokohama.jpeg'},
      {'title': 'Coton Hitachinaka Glamp Villa', 'city': 'Ибараки', 'country': '🇯🇵 Япония', 'main_photo': 'assets/hotels/hitachinake.jpeg'},
      // Румыния
      {'title': 'Casa vacanta Bran - Krista', 'city': 'Брашов', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/krista.jpeg'},
      {'title': 'Hotel Bastion', 'city': 'Синая', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/bastion.jpeg'},
      {'title': 'La Fontaine', 'city': 'Хунедоаре', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/la_fontaine.jpeg'},
      {'title': 'Savri House', 'city': 'Трансильвания', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/savri.jpeg'},
      {'title': 'Pensiunea Maria Sibiu', 'city': 'Трансильвания', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/maria.jpeg'},
      {'title': 'Valea Cu Pești', 'city': 'Карпаты', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/valea.jpeg'},
      {'title': 'La Conacul Vesel', 'city': 'Сапанта', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/la_conacul.jpeg'},
      {'title': 'Pensiunea Banffy', 'city': 'Харгита', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/banffy.jpeg'},
      {'title': 'SOHO Lodge Rasnov', 'city': 'Рышнов', 'country': '🇷🇴 Румыния', 'main_photo': 'assets/hotels/rasnov.jpeg'},
      // Франция
      {'title': 'Résidence Charles Floquet', 'city': 'Париж', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/paris.jpeg'},
      {'title': 'MOB Hotel Cannes', 'city': 'Канны', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/cannes.jpeg'},
      {'title': 'Saint James Paris', 'city': 'Париж', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/saint_james.jpeg'},
      {'title': 'Disneyland Hotel', 'city': 'Париж', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/disneyparis.jpeg'},
      {'title': 'Terre Blanche Hôtel Spa Golf Resort', 'city': 'Прованс', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/terre_blanche.jpeg'},
      {'title': 'LES HAUTS DE LOIRE', 'city': 'Долина Луар', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/loire.jpeg'},
      {'title': 'Hôtel Parc du Landreau', 'city': 'Вандея', 'country': '🇫🇷 Франция', 'main_photo': 'assets/hotels/parc.jpeg'},
      // Италия
      {'title': 'Colosseum Corner', 'city': 'Рим', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/colosseum.jpeg'},
      {'title': 'Residenza Paolo VI Hotel', 'city': 'Рим', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/residenza_paolo_vi.jpeg'},
      {'title': 'Urban Hive Milano', 'city': 'Милан', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/urban_hive_milano.jpeg'},
      {'title': 'Hotel degli Orafi', 'city': 'Флоренция', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/hotel degli orafi.jpeg'},
      {'title': 'Sina Palazzo Sant`Angelo', 'city': 'Венеция', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/sina_palazzo_santangelo.jpeg'},
      {'title': 'La Terrazza Sui Miracoli', 'city': 'Пиза', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/la_terrazza_sui_miracoli.jpeg'},
      {'title': 'Hotel Aurora', 'city': 'Верона', 'country': '🇮🇹 Италия', 'main_photo': 'assets/hotels/hotel_aurora.jpeg'},
      // Германия
      {'title': 'Excelsior Hotel Ernst', 'city': 'Кёльн', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/excelsior_hotel_ernst.jpeg'},
      {'title': 'Hilton Dresden', 'city': 'Дрезден', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/hilton_dresden.jpeg'},
      {'title': 'Hotel am Park in Rust beim Europa-Park', 'city': 'Руст', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/hotel_am_park.jpeg'},
      {'title': 'AMERON Hamburg Hotel Speicherstadt', 'city': 'Гамбург', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/ameron_hamburg.jpeg'},
      {'title': 'Novotel Berlin Mitte', 'city': 'Берлин', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/novotel_berlin_mitte.jpeg'},
      {'title': 'HYPERION Hotel Berlin', 'city': 'Берлин', 'country': '🇩🇪 Германия', 'main_photo': 'assets/hotels/hyperion_hotel_berlin.jpeg'},
      // Испания
      {'title': 'Oriente Palace Apartments', 'city': 'Мадрид', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/oriente_palace_apartments.jpeg'},
      {'title': 'Sercotel Rosellón', 'city': 'Барселона', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/sercotel_rosellon.jpeg'},
      {'title': 'Hotel Alcázar Sevilla', 'city': 'Севилья', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/hotel_alcazar_sevilla.jpeg'},
      {'title': 'Puerto Nest Hostel', 'city': 'Пуэрто-де-ла-Крус', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/puerto_nest_hostel.jpeg'},
      {'title': 'Finca de los Arandinos Bodega | Hotel', 'city': 'Риоха', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/finca_de_los_arandinos_bodega_hotel.jpeg'},
      {'title': 'Hotel Alda Entrearcos', 'city': 'Бургос', 'country': '🇪🇸 Испания', 'main_photo': 'assets/hotels/hotel_alda_entrearcos.jpeg'},
      // Англия
      {'title': 'Nobu Hotel London Portman Square', 'city': 'Лондон', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/nobu_hotel_london_portman_square.jpeg'},
      {'title': 'The Top House Inn', 'city': 'Корнуолл', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/the_top_house_inn.jpeg'},
      {'title': 'Little Parrock', 'city': 'Камбрия', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/little_parrock.jpeg'},
      {'title': 'Travelodge Brighton Seafront', 'city': 'Брайтон', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/travelodge_brighton_seafront.jpeg'},
      {'title': 'Fernleigh At The Bay', 'city': 'Северный Йоркшир', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/fernleigh_at_the_bay.jpeg'},
      {'title': 'Holiday Inn London - Regent`s Park by IHG', 'city': 'Лондон', 'country': '🏴󠁧󠁢󠁥󠁮󠁧󠁿 Англия', 'main_photo': 'assets/hotels/holiday_inn_london_regents_park.jpeg'},
    ];

    for (var hotel in hotels) {
      await db.rawInsert('''
        INSERT OR IGNORE INTO hotels(title, city, country, main_photo)
        VALUES (?, ?, ?, ?)
      ''', [hotel['title'], hotel['city'], hotel['country'], hotel['main_photo']]);
    }
  }

Future<void> _insertHotelPhotos(Database db) async {
  Map<String, List<String>> hotelPhotos = {
    // США
    'Yachtsman Resort': [
      'assets/hotels/yachtsman.jpeg',
      'assets/hotels/yachtsman2.jpeg',
      'assets/hotels/yachtsman3.jpeg',
    ],
    'The Mark Hotel': [
      'assets/hotels/mark.jpeg',
      'assets/hotels/mark2.jpeg',
      'assets/hotels/mark3.jpeg',
    ],
    'Phantom Ranch': [
      'assets/hotels/phantomranch.jpeg',
      'assets/hotels/phantomranch2.jpeg',
      'assets/hotels/phantomranch3.jpeg',
    ],
    'Malibu Beach Inn': [
      'assets/hotels/malibu.jpeg',
      'assets/hotels/malibu2.jpeg',
      'assets/hotels/malibu3.jpeg',
    ],
    'Disney`s Yacht Club Resort': [
      'assets/hotels/disney.jpeg',
      'assets/hotels/disney2.jpeg',
      'assets/hotels/disney3.jpeg',
    ],
    'The Merchant': [
      'assets/hotels/salem.jpeg',
      'assets/hotels/salem2.jpeg',
      'assets/hotels/salem3.jpeg',
    ],
    // Казахстан
    'The Ritz-Carlton': [
      'assets/hotels/astana.jpeg',
      'assets/hotels/astana2.jpeg',
      'assets/hotels/astana3.jpeg',
    ],
    'Чарын Визит-Центр': [
      'assets/hotels/charin.jpeg',
      'assets/hotels/charin2.jpeg',
      'assets/hotels/charin3.jpeg',
    ],
    'Alakol Resort': [
      'assets/hotels/alakol.jpeg',
      'assets/hotels/alakol2.jpeg',
      'assets/hotels/alakol3.jpeg',
    ],
    'Санаторий "Рахмановские Ключи"': [
      'assets/hotels/rahman.jpeg',
      'assets/hotels/rahman2.jpeg',
      'assets/hotels/rahman3.jpeg',
    ],
    'Renion Park Hotel': [
      'assets/hotels/almati.jpeg',
      'assets/hotels/almati2.jpeg',
      'assets/hotels/almati3.jpeg',
    ],
    // Япония
    'HOTEL SANKYO FUKUSHIMA': [
      'assets/hotels/fuji.jpeg',
      'assets/hotels/fuji2.jpeg',
      'assets/hotels/fuji3.jpeg',
    ],
    'Shibuya Excel Hotel Tokyu': [
      'assets/hotels/sibuya.jpeg',
      'assets/hotels/sibuya2.jpeg',
      'assets/hotels/sibuya3.jpeg',
    ],
    'Best Western Hotel Fino Tokyo Akihabara': [
      'assets/hotels/akihabara.jpeg',
      'assets/hotels/akihabara2.jpeg',
      'assets/hotels/akihabara3.jpeg',
    ],
    'Route Inn Dai 2 Ashikaga Hotel': [
      'assets/hotels/ashikaga.jpeg',
      'assets/hotels/ashikaga2.jpeg',
      'assets/hotels/ashikaga3.jpeg',
    ],
    'Okinawa Grand Mer Resort': [
      'assets/hotels/okinawa.jpeg',
      'assets/hotels/okinawa2.jpeg',
      'assets/hotels/okinawa3.jpeg',
    ],
    'Ranzan Hotel': [
      'assets/hotels/kyoto.jpeg',
      'assets/hotels/kyoto2.jpeg',
      'assets/hotels/kyoto3.jpeg',
    ],
    'HOTEL THE LEBEN OSAKA': [
      'assets/hotels/osaka.jpeg',
      'assets/hotels/osaka2.jpeg',
      'assets/hotels/osaka3.jpeg',
    ],
    'Tokyo Disney Celebration Hotel': [
      'assets/hotels/disneytokyo.jpeg',
      'assets/hotels/disneytokyo2.jpeg',
      'assets/hotels/disneytokyo3.jpeg',
    ],
    'Yokohama Sakuragicho Washington Hotel': [
      'assets/hotels/yokohama.jpeg',
      'assets/hotels/yokohama2.jpeg',
      'assets/hotels/yokohama3.jpeg',
    ],
    'Coton Hitachinaka Glamp Villa': [
      'assets/hotels/hitachinake.jpeg',
      'assets/hotels/hitachinake2.jpeg',
      'assets/hotels/hitachinake3.jpeg',
    ],
    // Румыния
    'Casa vacanta Bran - Krista': [
      'assets/hotels/krista.jpeg',
      'assets/hotels/krista2.jpeg',
      'assets/hotels/krista3.jpeg',
    ],
    'Hotel Bastion': [
      'assets/hotels/bastion.jpeg',
      'assets/hotels/bastion2.jpeg',
      'assets/hotels/bastion3.jpeg',
    ],
    'La Fontaine': [
      'assets/hotels/la_fontaine.jpeg',
      'assets/hotels/la_fontaine2.jpeg',
      'assets/hotels/la_fontaine3.jpeg',
    ],
    'Savri House': [
      'assets/hotels/savri.jpeg',
      'assets/hotels/savri2.jpeg',
      'assets/hotels/savri3.jpeg',
    ],
    'Pensiunea Maria Sibiu': [
      'assets/hotels/maria.jpeg',
      'assets/hotels/maria2.jpeg',
      'assets/hotels/maria3.jpeg',
    ],
    'Valea Cu Pești': [
      'assets/hotels/valea.jpeg',
      'assets/hotels/valea2.jpeg',
      'assets/hotels/valea3.jpeg',
    ],
    'La Conacul Vesel': [
      'assets/hotels/la_conacul.jpeg',
      'assets/hotels/la_conacul2.jpeg',
      'assets/hotels/la_conacul3.jpeg',
    ],
    'Pensiunea Banffy': [
      'assets/hotels/banffy.jpeg',
      'assets/hotels/banffy2.jpeg',
      'assets/hotels/banffy3.jpeg',
    ],
    'SOHO Lodge Rasnov': [
      'assets/hotels/rasnov.jpeg',
      'assets/hotels/rasnov2.jpeg',
      'assets/hotels/rasnov3.jpeg',
    ],
    // Франция
    'Résidence Charles Floquet': [
      'assets/hotels/paris.jpeg',
      'assets/hotels/paris2.jpeg',
      'assets/hotels/paris3.jpeg',
    ],
    'MOB Hotel Cannes': [
      'assets/hotels/cannes.jpeg',
      'assets/hotels/cannes2.jpeg',
      'assets/hotels/cannes3.jpeg',
    ],
    'Saint James Paris': [
      'assets/hotels/saint_james.jpeg',
      'assets/hotels/saint_james2.jpeg',
      'assets/hotels/saint_james3.jpeg',
    ],
    'Disneyland Hotel': [
      'assets/hotels/disneyparis.jpeg',
      'assets/hotels/disneyparis2.jpeg',
      'assets/hotels/disneyparis3.jpeg',
    ],
    'Terre Blanche Hôtel Spa Golf Resort': [
      'assets/hotels/terre_blanche.jpeg',
      'assets/hotels/terre_blanche2.jpeg',
      'assets/hotels/terre_blanche3.jpeg',
    ],
    'LES HAUTS DE LOIRE': [
      'assets/hotels/loire.jpeg',
      'assets/hotels/loire2.jpeg',
      'assets/hotels/loire3.jpeg',
    ],
    'Hôtel Parc du Landreau': [
      'assets/hotels/parc.jpeg',
      'assets/hotels/parc2.jpeg',
      'assets/hotels/parc3.jpeg',
    ],
    // Италия
    'Colosseum Corner': [ 
      'assets/hotels/colosseum.jpeg',
      'assets/hotels/colosseum2.jpeg',
      'assets/hotels/colosseum3.jpeg',
    ],
    'Residenza Paolo VI Hotel': [
      'assets/hotels/residenza_paolo_vi.jpeg',
      'assets/hotels/residenza_paolo_vi2.jpeg',
      'assets/hotels/residenza_paolo_vi3.jpeg',
    ],
    'Urban Hive Milano': [
      'assets/hotels/urban_hive_milano.jpeg',
      'assets/hotels/urban_hive_milano2.jpeg',
      'assets/hotels/urban_hive_milano3.jpeg',
    ],
    'Hotel degli Orafi': [
      'assets/hotels/hotel degli orafi.jpeg',
      'assets/hotels/hotel degli orafi2.jpeg',
      'assets/hotels/hotel degli orafi3.jpeg',
    ],
    'Sina Palazzo Sant`Angelo': [
      'assets/hotels/sina_palazzo_santangelo.jpeg',
      'assets/hotels/sina_palazzo_santangelo2.jpeg',
      'assets/hotels/sina_palazzo_santangelo3.jpeg',
    ],
    'La Terrazza Sui Miracoli': [
      'assets/hotels/la_terrazza_sui_miracoli.jpeg',
      'assets/hotels/la_terrazza_sui_miracoli2.jpeg',
      'assets/hotels/la_terrazza_sui_miracoli3.jpeg',
    ],
    'Hotel Aurora': [
      'assets/hotels/hotel_aurora.jpeg',
      'assets/hotels/hotel_aurora2.jpeg',
      'assets/hotels/hotel_aurora3.jpeg',
    ],
    // Германия
    'Excelsior Hotel Ernst': [
      'assets/hotels/excelsior_hotel_ernst.jpeg',
      'assets/hotels/excelsior_hotel_ernst2.jpeg',
      'assets/hotels/excelsior_hotel_ernst3.jpeg',
    ],
    'Hilton Dresden': [
      'assets/hotels/hilton_dresden.jpeg',
      'assets/hotels/hilton_dresden2.jpeg',
      'assets/hotels/hilton_dresden3.jpeg',
    ],
    'Hotel am Park in Rust beim Europa-Park': [
      'assets/hotels/hotel_am_park.jpeg',
      'assets/hotels/hotel_am_park2.jpeg',
      'assets/hotels/hotel_am_park3.jpeg',
    ],
    'AMERON Hamburg Hotel Speicherstadt': [
      'assets/hotels/ameron_hamburg.jpeg',
      'assets/hotels/ameron_hamburg2.jpeg',
      'assets/hotels/ameron_hamburg3.jpeg',
    ],
    'Novotel Berlin Mitte': [
      'assets/hotels/novotel_berlin_mitte.jpeg',
      'assets/hotels/novotel_berlin_mitte2.jpeg',
      'assets/hotels/novotel_berlin_mitte3.jpeg',
    ],
    'HYPERION Hotel Berlin': [
      'assets/hotels/hyperion_hotel_berlin.jpeg',
      'assets/hotels/hyperion_hotel_berlin2.jpeg',
      'assets/hotels/hyperion_hotel_berlin3.jpeg',
    ],
    // Испания
    'Oriente Palace Apartments': [
      'assets/hotels/oriente_palace_apartments.jpeg',
      'assets/hotels/oriente_palace_apartments2.jpeg',
      'assets/hotels/oriente_palace_apartments3.jpeg',
    ],
    'Sercotel Rosellón': [
      'assets/hotels/sercotel_rosellon.jpeg',
      'assets/hotels/sercotel_rosellon2.jpeg',
      'assets/hotels/sercotel_rosellon3.jpeg',
    ],
    'Hotel Alcázar Sevilla': [
      'assets/hotels/hotel_alcazar_sevilla.jpeg',
      'assets/hotels/hotel_alcazar_sevilla2.jpeg',
      'assets/hotels/hotel_alcazar_sevilla3.jpeg',
    ],
    'Puerto Nest Hostel': [
      'assets/hotels/puerto_nest_hostel.jpeg',
      'assets/hotels/puerto_nest_hostel2.jpeg',
      'assets/hotels/puerto_nest_hostel3.jpeg',
    ],
    'Finca de los Arandinos Bodega | Hotel': [
      'assets/hotels/finca_de_los_arandinos_bodega_hotel.jpeg',
      'assets/hotels/finca_de_los_arandinos_bodega_hotel2.jpeg',
      'assets/hotels/finca_de_los_arandinos_bodega_hotel3.jpeg',
    ],
    'Hotel Alda Entrearcos': [
      'assets/hotels/hotel_alda_entrearcos.jpeg',
      'assets/hotels/hotel_alda_entrearcos2.jpeg',
      'assets/hotels/hotel_alda_entrearcos3.jpeg',
    ],
    // Англия
    'Nobu Hotel London Portman Square': [
      'assets/hotels/nobu_hotel_london_portman_square.jpeg',
      'assets/hotels/nobu_hotel_london_portman_square2.jpeg',
      'assets/hotels/nobu_hotel_london_portman_square3.jpeg',
    ],
    'The Top House Inn': [
      'assets/hotels/the_top_house_inn.jpeg',
      'assets/hotels/the_top_house_inn2.jpeg',
      'assets/hotels/the_top_house_inn3.jpeg',
    ],
    'Little Parrock': [
      'assets/hotels/little_parrock.jpeg',
      'assets/hotels/little_parrock2.jpeg',
      'assets/hotels/little_parrock3.jpeg',
    ],
    'Travelodge Brighton Seafront': [
      'assets/hotels/travelodge_brighton_seafront.jpeg',
      'assets/hotels/travelodge_brighton_seafront2.jpeg',
      'assets/hotels/travelodge_brighton_seafront3.jpeg',
    ],
    'Fernleigh At The Bay': [
      'assets/hotels/fernleigh_at_the_bay.jpeg',
      'assets/hotels/fernleigh_at_the_bay2.jpeg',
      'assets/hotels/fernleigh_at_the_bay3.jpeg',
    ],
    'Holiday Inn London - Regent`s Park by IHG': [
      'assets/hotels/holiday_inn_london_regents_park.jpeg',
      'assets/hotels/holiday_inn_london_regents_park2.jpeg',
      'assets/hotels/holiday_inn_london_regents_park3.jpeg',
    ],
  };

  for (var entry in hotelPhotos.entries) {
    final res = await db.query(
      'hotels',
      columns: ['id'],
      where: 'title = ?',
      whereArgs: [entry.key],
    );

    if (res.isEmpty) continue;
    final hotelId = res.first['id'] as int;

    for (var photoPath in entry.value) {
      await db.rawInsert('''
        INSERT OR IGNORE INTO hotel_photos(hotel_id, photo)
        VALUES (?, ?)
      ''', [hotelId, photoPath]);
    }
  }
}
}