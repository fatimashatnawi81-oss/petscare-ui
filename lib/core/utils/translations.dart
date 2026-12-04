String translatePetType(String type) {
  switch (type.toLowerCase()) {
    case 'dog':
      return 'كلب';
    case 'cat':
      return 'قطة';
    case 'bird':
      return 'طائر';
    case 'fish':
      return 'سمكة';
    case 'rabbit':
      return 'أرنب';
    default:
      return type;
  }
}

String translateHealthType(String type) {
  switch (type.toLowerCase()) {
    case 'vet_visit':
      return 'زيارة طبيب';
    case 'vaccination':
      return 'تطعيم';
    case 'medication':
      return 'دواء';
    case 'surgery':
      return 'عملية جراحية';
    case 'allergy':
      return 'حساسية';
    default:
      return 'فحص عام';
  }
}

String translateCategory(String category) {
  switch (category.toLowerCase()) {
    case 'water':
      return 'ماء';
    case 'feeding':
    case 'food':
      return 'إطعام';
    case 'walk':
      return 'تمشية';
    case 'medication':
    case 'medicine':
      return 'دواء';
    case 'grooming':
      return 'عناية';
    default:
      return category;
  }
}
