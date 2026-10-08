db = db.getSiblingDB('rentafriend');

db.companions.insertMany([
  { user_id: 1, name: 'Mika Tanaka', bio: 'Shopping buddy with an eye for fashion.',
    languages: ['es', 'en', 'ja'], city: 'Bogotá', services: ['shopping', 'events'], hourly_rate: 25000 },
  { user_id: 2, name: 'Daniel Rojas', bio: 'Great wedding guest and conversation partner.',
    languages: ['es', 'en'], city: 'Bogotá', services: ['weddings', 'events'], hourly_rate: 30000 },
  { user_id: 3, name: 'Sofia Herrera', bio: 'Happy to practice languages while we walk around.',
    languages: ['es', 'en', 'fr'], city: 'Medellín', services: ['shopping', 'language_practice'], hourly_rate: 28000 }
]);

db.reviews.createIndex({ companion_id: 1 });
db.companions.createIndex({ services: 1 });
