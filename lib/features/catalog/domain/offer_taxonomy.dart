/// Catégories proposées à la création d'une offre. La valeur envoyée au
/// serveur est toujours le français (« Mode › Robes »), l'affichage suit la langue.
class OfferCategory {
  const OfferCategory(this.fr, this.en, [this.children = const []]);

  final String fr;
  final String en;
  final List<OfferCategory> children;

  String label(String lang) => lang == 'en' ? en : fr;
}

const productCategories = [
  OfferCategory('Mode', 'Fashion', [
    OfferCategory('Robes', 'Dresses'),
    OfferCategory('Chemises', 'Shirts'),
    OfferCategory('Pantalons', 'Trousers'),
    OfferCategory('Tenues sur mesure', 'Tailored outfits'),
    OfferCategory('Chaussures', 'Shoes'),
    OfferCategory('Accessoires', 'Accessories'),
  ]),
  OfferCategory('Téléphones et high-tech', 'Phones and tech', [
    OfferCategory('Téléphones', 'Phones'),
    OfferCategory('Audio', 'Audio'),
    OfferCategory('Ordinateurs', 'Computers'),
    OfferCategory('Accessoires', 'Accessories'),
  ]),
  OfferCategory('Maison', 'Home', [
    OfferCategory('Meubles', 'Furniture'),
    OfferCategory('Décoration', 'Decor'),
    OfferCategory('Cuisine', 'Kitchen'),
  ]),
  OfferCategory('Beauté', 'Beauty', [
    OfferCategory('Soins', 'Skincare'),
    OfferCategory('Maquillage', 'Makeup'),
    OfferCategory('Cheveux', 'Hair'),
  ]),
  OfferCategory('Gastronomie', 'Food', [
    OfferCategory('Plats', 'Meals'),
    OfferCategory('Pâtisserie', 'Pastry'),
    OfferCategory('Boissons', 'Drinks'),
  ]),
];

const serviceCategories = [
  OfferCategory('Bien-être', 'Wellness', [
    OfferCategory('Massage', 'Massage'),
    OfferCategory('Soins du corps', 'Body care'),
  ]),
  OfferCategory('Beauté', 'Beauty', [
    OfferCategory('Coiffure', 'Hairdressing'),
    OfferCategory('Manucure', 'Manicure'),
    OfferCategory('Maquillage', 'Makeup'),
  ]),
  OfferCategory('Artisanat', 'Crafts', [
    OfferCategory('Couture', 'Sewing'),
    OfferCategory('Réparation', 'Repairs'),
  ]),
  OfferCategory('Formation', 'Training', [
    OfferCategory('Cours', 'Lessons'),
    OfferCategory('Coaching', 'Coaching'),
  ]),
];

/// Tailles proposées (vêtements, chaussures).
const clothingSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
const shoeSizes = [
  '36',
  '37',
  '38',
  '39',
  '40',
  '41',
  '42',
  '43',
  '44',
  '45',
  '46',
];
const kidsShoeSizes = [
  '20',
  '21',
  '22',
  '23',
  '24',
  '25',
  '26',
  '27',
  '28',
  '29',
  '30',
  '31',
  '32',
  '33',
  '34',
  '35',
];
