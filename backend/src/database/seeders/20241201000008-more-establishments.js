'use strict';
const { v4: uuidv4 } = require('uuid');

/** @type {import('sequelize-cli').Migration} */
module.exports = {
  async up(queryInterface, Sequelize) {
    const now = new Date();

    // Get partners
    const partners = await queryInterface.sequelize.query(
      `SELECT p.id as partner_id, p.company_name, u.wilaya_id 
       FROM partners p 
       JOIN users u ON p.user_id = u.id 
       WHERE p.status = 'approved';`,
      { type: Sequelize.QueryTypes.SELECT }
    );
    const partnerMap = {};
    partners.forEach(p => { partnerMap[p.company_name] = { id: p.partner_id, wilaya_id: p.wilaya_id }; });

    // Get categories and subcategories
    const subcategories = await queryInterface.sequelize.query(
      `SELECT id, slug, category_id FROM subcategories;`,
      { type: Sequelize.QueryTypes.SELECT }
    );
    const subMap = {};
    subcategories.forEach(s => { subMap[s.slug] = { id: s.id, category_id: s.category_id }; });

    // Get communes
    const communes = await queryInterface.sequelize.query(
      `SELECT id, code, wilaya_id FROM communes;`,
      { type: Sequelize.QueryTypes.SELECT }
    );
    const communeMap = {};
    communes.forEach(c => { communeMap[c.code] = { id: c.id, wilaya_id: c.wilaya_id }; });

    // Standard opening hours
    const standardHours = JSON.stringify({
      monday: { open: '08:00', close: '18:00', is_closed: false },
      tuesday: { open: '08:00', close: '18:00', is_closed: false },
      wednesday: { open: '08:00', close: '18:00', is_closed: false },
      thursday: { open: '08:00', close: '18:00', is_closed: false },
      friday: { open: '08:00', close: '12:00', is_closed: false },
      saturday: { open: '08:00', close: '18:00', is_closed: false },
      sunday: { is_closed: true }
    });

    const restaurantHours = JSON.stringify({
      monday: { open: '11:00', close: '23:00', is_closed: false },
      tuesday: { open: '11:00', close: '23:00', is_closed: false },
      wednesday: { open: '11:00', close: '23:00', is_closed: false },
      thursday: { open: '11:00', close: '23:00', is_closed: false },
      friday: { open: '13:00', close: '23:00', is_closed: false },
      saturday: { open: '11:00', close: '23:30', is_closed: false },
      sunday: { open: '11:00', close: '22:00', is_closed: false }
    });

    // Additional establishments data
    const additionalEstablishments = [
      // === More ALGER establishments ===
      {
        partner: 'Restaurant El Djazair',
        name: 'Grill House Bab El Oued',
        name_ar: 'غريل هاوس باب الواد',
        slug: 'grill-house-bab-el-oued',
        description: 'Spécialiste des grillades et viandes. Brochettes, côtelettes, merguez préparées sur charbon de bois. Ambiance conviviale.',
        description_ar: 'متخصص في المشاوي واللحوم. شيش، كوتليت، مرقاز محضر على الفحم. جو ودي.',
        subcategory: 'grillades',
        commune: '1605',
        address: '23 Rue Mohamed Belouizdad, Bab El Oued',
        address_ar: '23 شارع محمد بلوزداد، باب الوادي',
        latitude: 36.7908,
        longitude: 3.0506,
        phone: '023111222',
        whatsapp: '0551111222',
        price_range: '$$',
        services: ['Sur place', 'À emporter'],
        amenities: ['Climatisation'],
        tags: ['grillades', 'viande', 'brochettes', 'charbon']
      },
      {
        partner: 'Salon de Coiffure Nour',
        name: 'Institut Beauté Yasmine',
        name_ar: 'معهد جمال ياسمين',
        slug: 'institut-beaute-yasmine-alger',
        description: 'Institut de beauté complet pour femmes. Soins du visage, épilation, soins corps, massages relaxants, maquillage mariée.',
        description_ar: 'معهد تجميل شامل للنساء. عناية بالوجه، إزالة الشعر، عناية بالجسم، تدليك استرخاء، مكياج عروس.',
        subcategory: 'institut-beaute',
        commune: '1610',
        address: '56 Avenue Ahmed Ghermoul, Bir Mourad Rais',
        address_ar: '56 شارع أحمد غرمول، بئر مراد رايس',
        latitude: 36.7367,
        longitude: 3.0478,
        phone: '023222333',
        whatsapp: '0552222333',
        price_range: '$$$',
        services: ['Soins visage', 'Épilation', 'Massage', 'Maquillage mariée'],
        amenities: ['Climatisation', 'Parking', 'Accès handicapés'],
        tags: ['beauté', 'soins', 'épilation', 'mariée']
      },
      {
        partner: 'Location Auto Plus',
        name: 'Lavage Auto Premium',
        name_ar: 'غسيل سيارات بريميوم',
        slug: 'lavage-auto-premium-alger',
        description: 'Centre de lavage automobile haut de gamme. Lavage intérieur/extérieur, polish, traitement céramique, nettoyage cuir.',
        description_ar: 'مركز غسيل سيارات راقي. غسيل داخلي/خارجي، بوليش، معالجة سيراميك، تنظيف جلد.',
        subcategory: 'lavage-auto',
        commune: '1616',
        address: 'Rue des Fusillés, El Harrach',
        address_ar: 'شارع الشهداء، الحراش',
        latitude: 36.7167,
        longitude: 3.1333,
        phone: '023333444',
        whatsapp: '0553333444',
        price_range: '$$',
        services: ['Lavage complet', 'Polish', 'Traitement céramique', 'Nettoyage intérieur'],
        amenities: ['Salle d\'attente', 'WiFi gratuit', 'Café offert'],
        tags: ['lavage', 'auto', 'polish', 'nettoyage']
      },
      {
        partner: 'Spa & Hammam Relaxation',
        name: 'Centre Massage Zen',
        name_ar: 'مركز تدليك زين',
        slug: 'centre-massage-zen-alger',
        description: 'Centre de massage thérapeutique et relaxation. Massage suédois, thaï, aux pierres chaudes, aromathérapie.',
        description_ar: 'مركز تدليك علاجي واسترخاء. تدليك سويدي، تايلاندي، بالحجارة الساخنة، علاج بالروائح.',
        subcategory: 'massage',
        commune: '1613',
        address: '12 Chemin des Crêtes, Ben Aknoun',
        address_ar: '12 طريق القمم، بن عكنون',
        latitude: 36.7608,
        longitude: 3.0081,
        phone: '023444555',
        whatsapp: '0554444555',
        price_range: '$$$',
        services: ['Massage suédois', 'Massage thaï', 'Pierres chaudes', 'Aromathérapie'],
        amenities: ['Climatisation', 'Parking', 'Musique relaxante'],
        tags: ['massage', 'relaxation', 'thérapie', 'zen']
      },

      // === More ORAN establishments ===
      {
        partner: 'Garage Auto Amine',
        name: 'Électricien Auto Expert',
        name_ar: 'كهربائي سيارات خبير',
        slug: 'electricien-auto-expert-oran',
        description: 'Spécialiste en électricité automobile. Diagnostic électronique, installation alarmes, autoradio, climatisation auto.',
        description_ar: 'متخصص في كهرباء السيارات. تشخيص إلكتروني، تركيب أجهزة إنذار، راديو، تكييف السيارات.',
        subcategory: 'electricien-auto',
        commune: '3102',
        address: '45 Boulevard Millénium, Es Sénia',
        address_ar: '45 شارع الألفية، السانية',
        latitude: 36.6500,
        longitude: -0.6333,
        phone: '041555666',
        whatsapp: '0555555666',
        price_range: '$$',
        services: ['Diagnostic', 'Alarme', 'Autoradio', 'Climatisation'],
        amenities: ['Parking'],
        tags: ['électricité', 'auto', 'diagnostic', 'alarme']
      },
      {
        partner: 'Pizza Napoli',
        name: 'Restaurant La Méditerranée',
        name_ar: 'مطعم البحر الأبيض المتوسط',
        slug: 'restaurant-mediterranee-oran',
        description: 'Restaurant de poissons et fruits de mer frais. Spécialités méditerranéennes, bouillabaisse, poisson grillé, paella.',
        description_ar: 'مطعم أسماك ومأكولات بحرية طازجة. تخصصات متوسطية، حساء السمك، سمك مشوي، بايلا.',
        subcategory: 'restaurant-poisson',
        commune: '3101',
        address: 'Front de Mer, Oran',
        address_ar: 'الواجهة البحرية، وهران',
        latitude: 35.7100,
        longitude: -0.6400,
        phone: '041666777',
        whatsapp: '0556666777',
        price_range: '$$$',
        services: ['Sur place', 'Réservation', 'Événements'],
        amenities: ['Vue mer', 'Terrasse', 'Climatisation', 'Parking'],
        tags: ['poisson', 'fruits de mer', 'méditerranéen', 'vue mer']
      },

      // === More CONSTANTINE establishments ===
      {
        partner: 'Hôtel Cirta Palace',
        name: 'Appart-Hôtel Le Rocher',
        name_ar: 'شقة فندقية الصخرة',
        slug: 'appart-hotel-rocher-constantine',
        description: 'Appartements hôteliers tout équipés avec vue sur le Rhumel. Idéal pour séjours longue durée, familles et hommes d\'affaires.',
        description_ar: 'شقق فندقية مجهزة بالكامل مع إطلالة على وادي الرمال. مثالي للإقامات الطويلة، العائلات ورجال الأعمال.',
        subcategory: 'appart-hotel',
        commune: '2501',
        address: '78 Rue Larbi Ben M\'hidi, Constantine',
        address_ar: '78 شارع العربي بن مهيدي، قسنطينة',
        latitude: 36.3600,
        longitude: 6.6100,
        phone: '031777888',
        whatsapp: '0557777888',
        price_range: '$$$',
        services: ['Cuisine équipée', 'Ménage', 'WiFi', 'Parking'],
        amenities: ['WiFi gratuit', 'Climatisation', 'Cuisine', 'Machine à laver'],
        tags: ['appartement', 'hôtel', 'longue durée', 'vue']
      },
      {
        partner: 'Salle des Fêtes El Amir',
        name: 'Studio Photo Memories',
        name_ar: 'ستوديو صور ذكريات',
        slug: 'studio-photo-memories-constantine',
        description: 'Studio photo professionnel. Photos portrait, mariage, événements, shooting mode, photos d\'identité, impression.',
        description_ar: 'استوديو تصوير احترافي. صور شخصية، زفاف، مناسبات، جلسات تصوير أزياء، صور هوية، طباعة.',
        subcategory: 'photographe',
        commune: '2501',
        address: '15 Place Si El Houas, Constantine',
        address_ar: '15 ساحة سي الحواس، قسنطينة',
        latitude: 36.3680,
        longitude: 6.6180,
        phone: '031888999',
        whatsapp: '0558888999',
        price_range: '$$',
        services: ['Portrait', 'Mariage', 'Événements', 'Photo identité', 'Impression'],
        amenities: ['Climatisation', 'Studio équipé'],
        tags: ['photo', 'photographe', 'mariage', 'portrait']
      },

      // === More ANNABA establishments ===
      {
        partner: 'Pharmacie Centrale',
        name: 'Dr. Belkacem - Médecin Généraliste',
        name_ar: 'د. بلقاسم - طبيب عام',
        slug: 'dr-belkacem-medecin-annaba',
        description: 'Cabinet médical de médecine générale. Consultations adultes et enfants, certificats médicaux, suivi maladies chroniques.',
        description_ar: 'عيادة طب عام. استشارات للكبار والأطفال، شهادات طبية، متابعة الأمراض المزمنة.',
        subcategory: 'medecin-generaliste',
        commune: '2301',
        address: '89 Rue Ibn Khaldoun, Annaba',
        address_ar: '89 شارع ابن خلدون، عنابة',
        latitude: 36.8950,
        longitude: 7.7600,
        phone: '038999111',
        whatsapp: '0559999111',
        price_range: '$$',
        services: ['Consultation', 'Certificat médical', 'Suivi chronique', 'Vaccination'],
        amenities: ['Climatisation', 'Salle d\'attente'],
        tags: ['médecin', 'généraliste', 'consultation', 'santé']
      },

      // === More TIZI OUZOU establishments ===
      {
        partner: 'Café Djurdjura',
        name: 'Pâtisserie Tizi Sucré',
        name_ar: 'حلويات تيزي السكرية',
        slug: 'patisserie-tizi-sucre',
        description: 'Pâtisserie traditionnelle kabyle et orientale. Makrout, baklawa, cornes de gazelle, gâteaux pour événements.',
        description_ar: 'حلويات قبائلية وشرقية تقليدية. مقروط، بقلاوة، كعب الغزال، كعك للمناسبات.',
        subcategory: 'patisserie',
        commune: '1501',
        address: '34 Avenue Abane Ramdane, Tizi Ouzou',
        address_ar: '34 شارع عبان رمضان، تيزي وزو',
        latitude: 36.7150,
        longitude: 4.0500,
        phone: '026111222',
        whatsapp: '0561112222',
        price_range: '$',
        services: ['Vente sur place', 'Commande', 'Événements'],
        amenities: ['Climatisation'],
        tags: ['pâtisserie', 'kabyle', 'traditionnel', 'gâteau']
      },
      {
        partner: 'Café Djurdjura',
        name: 'École de Langues Imedyazen',
        name_ar: 'مدرسة لغات إمديازن',
        slug: 'ecole-langues-imedyazen-tizi',
        description: 'Centre de formation en langues. Anglais, français, allemand, tamazight. Cours pour tous niveaux, préparation examens.',
        description_ar: 'مركز تدريب لغات. إنجليزية، فرنسية، ألمانية، أمازيغية. دروس لجميع المستويات، تحضير امتحانات.',
        subcategory: 'ecole-langues',
        commune: '1502',
        address: '67 Rue des Martyrs, Draa Ben Khedda',
        address_ar: '67 شارع الشهداء، ذراع بن خدة',
        latitude: 36.7333,
        longitude: 3.9667,
        phone: '026222333',
        whatsapp: '0562223333',
        price_range: '$$',
        services: ['Cours collectifs', 'Cours particuliers', 'Préparation examens', 'Certification'],
        amenities: ['Climatisation', 'Salle multimédia', 'Bibliothèque'],
        tags: ['langues', 'anglais', 'français', 'tamazight', 'formation']
      }
    ];

    // Build establishments array
    const establishmentsToInsert = additionalEstablishments.map(est => {
      const partner = partnerMap[est.partner];
      const sub = subMap[est.subcategory];
      const commune = communeMap[est.commune];

      if (!partner || !sub || !commune) {
        console.log(`Skipping ${est.name}: missing data`);
        return null;
      }

      return {
        id: uuidv4(),
        partner_id: partner.id,
        category_id: sub.category_id,
        subcategory_id: sub.id,
        wilaya_id: commune.wilaya_id,
        commune_id: commune.id,
        name: est.name,
        name_ar: est.name_ar,
        slug: est.slug,
        description: est.description,
        description_ar: est.description_ar,
        address: est.address,
        address_ar: est.address_ar,
        latitude: est.latitude,
        longitude: est.longitude,
        phone: est.phone,
        whatsapp: est.whatsapp,
        email: est.email || null,
        website: est.website || null,
        opening_hours: est.subcategory.includes('restaurant') || est.subcategory.includes('cafe') || est.subcategory.includes('patisserie') ? restaurantHours : standardHours,
        price_range: est.price_range,
        services: JSON.stringify(est.services),
        amenities: JSON.stringify(est.amenities),
        tags: JSON.stringify(est.tags),
        status: 'active',
        is_verified: true,
        is_featured: Math.random() > 0.7, // 30% chance to be featured
        average_rating: (3.5 + Math.random() * 1.5).toFixed(2),
        total_reviews: Math.floor(Math.random() * 50) + 5,
        total_views: Math.floor(Math.random() * 1000) + 100,
        total_favorites: Math.floor(Math.random() * 100) + 10,
        total_calls: Math.floor(Math.random() * 200) + 20,
        total_whatsapp_clicks: Math.floor(Math.random() * 150) + 10,
        created_at: now,
        updated_at: now
      };
    }).filter(est => est !== null);

    if (establishmentsToInsert.length > 0) {
      await queryInterface.bulkInsert('establishments', establishmentsToInsert, {});
    }
  },

  async down(queryInterface, Sequelize) {
    // Only delete establishments created by this seeder
    const slugs = [
      'grill-house-bab-el-oued',
      'institut-beaute-yasmine-alger',
      'lavage-auto-premium-alger',
      'centre-massage-zen-alger',
      'electricien-auto-expert-oran',
      'restaurant-mediterranee-oran',
      'appart-hotel-rocher-constantine',
      'studio-photo-memories-constantine',
      'dr-belkacem-medecin-annaba',
      'patisserie-tizi-sucre',
      'ecole-langues-imedyazen-tizi'
    ];

    await queryInterface.bulkDelete('establishments', {
      slug: { [Sequelize.Op.in]: slugs }
    }, {});
  }
};
