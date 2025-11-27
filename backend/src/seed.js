const { db } = require('./config/firebaseAdmin');

async function seedData() {
  // 🏥 Établissements médicaux au Burkina Faso
  await db.collection('medical_facilities').add({
    name: 'Centre Hospitalier Universitaire Yalgado Ouédraogo',
    type: 'hospital',
    address: 'Avenue de l’Indépendance, Ouagadougou, Burkina Faso',
    phone: '+226 25 30 66 00',
    hours: 'Lun-Dim 24h/24',
    latitude: 12.3686,
    longitude: -1.5271,
    isOpenNow: true
  });

  await db.collection('medical_facilities').add({
    name: 'Centre Médical avec Antenne Chirurgicale de Bobo-Dioulasso',
    type: 'hospital',
    address: 'Bobo-Dioulasso, Burkina Faso',
    phone: '+226 20 97 00 00',
    hours: 'Lun-Dim 24h/24',
    latitude: 11.1771,
    longitude: -4.2979,
    isOpenNow: true
  });

  await db.collection('medical_facilities').add({
    name: 'Clinique Notre Dame de la Paix',
    type: 'clinic',
    address: 'Ouagadougou, Burkina Faso',
    phone: '+226 25 36 12 34',
    hours: 'Lun-Ven 8h-20h; Sam 9h-14h',
    latitude: 12.3714,
    longitude: -1.5197,
    isOpenNow: true
  });

  await db.collection('medical_facilities').add({
    name: 'Clinique Philadelphie',
    type: 'clinic',
    address: 'Quartier Pissy, Ouagadougou, Burkina Faso',
    phone: '+226 25 37 45 67',
    hours: 'Lun-Ven 7h-19h; Dim fermé',
    latitude: 12.3600,
    longitude: -1.5400,
    isOpenNow: true
  });

  await db.collection('medical_facilities').add({
    name: 'Pharmacie de la Paix',
    type: 'pharmacy',
    address: 'Quartier Koulouba, Ouagadougou, Burkina Faso',
    phone: '+226 25 31 45 67',
    hours: 'Lun-Dim 7h-22h',
    latitude: 12.3650,
    longitude: -1.5330,
    isOpenNow: true
  });

  await db.collection('medical_facilities').add({
    name: 'Pharmacie du Rail',
    type: 'pharmacy',
    address: 'Bobo-Dioulasso, Burkina Faso',
    phone: '+226 20 97 12 34',
    hours: 'Lun-Dim 8h-21h',
    latitude: 11.1780,
    longitude: -4.3000,
    isOpenNow: true
  });

  // 🩺 Instructions de premiers secours
  await db.collection('first_aid_instructions').add({
    title: 'Arrêt cardiaque',
    description: '1. Appelez immédiatement le 101 (numéro d’urgence au Burkina Faso). 2. Commencez la réanimation cardio-pulmonaire (RCP). 3. Continuez jusqu’à l’arrivée des secours.',
    category: 'cardiaque',
    imageUrl: 'gs://your-bucket/images/rcp.jpg'
  });

  await db.collection('first_aid_instructions').add({
    title: 'Brûlure',
    description: '1. Refroidissez la zone brûlée avec de l’eau propre pendant au moins 10 minutes. 2. Ne percez pas les cloques. 3. Couvrez avec un linge propre et sec. 4. Consultez un centre de santé.',
    category: 'trauma',
    imageUrl: 'gs://your-bucket/images/brulure.jpg'
  });

  await db.collection('first_aid_instructions').add({
    title: 'Fracture',
    description: '1. Immobilisez le membre blessé. 2. Ne tentez pas de remettre l’os en place. 3. Appelez les urgences ou rendez-vous au centre de santé le plus proche.',
    category: 'trauma',
    imageUrl: 'gs://your-bucket/images/fracture.jpg'
  });

  await db.collection('first_aid_instructions').add({
    title: 'Étourdissement / Malaise',
    description: '1. Allongez la personne. 2. Surélevez ses jambes. 3. Vérifiez sa respiration. 4. Appelez les secours si le malaise persiste.',
    category: 'general',
    imageUrl: 'gs://your-bucket/images/malaise.jpg'
  });

  await db.collection('first_aid_instructions').add({
    title: 'Hémorragie',
    description: '1. Comprimez la plaie avec un linge propre. 2. Maintenez la pression. 3. Appelez les urgences si le saignement est abondant.',
    category: 'trauma',
    imageUrl: 'gs://your-bucket/images/hemorragie.jpg'
  });

  await db.collection('first_aid_instructions').add({
    title: 'Piqûre de serpent',
    description: '1. Gardez la personne immobile. 2. Ne sucez pas la plaie. 3. Immobilisez le membre atteint. 4. Transportez rapidement vers un centre de santé.',
    category: 'animal',
    imageUrl: 'gs://your-bucket/images/serpent.jpg'
  });

  console.log('✅ Données du Burkina Faso insérées dans Firestore (facilities + first aid) !');
}

seedData();