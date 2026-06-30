/// Canonical department names and stable Firestore document IDs used to wire
/// employees ↔ departments across seeding and the admin UI.
class DepartmentCatalog {
  DepartmentCatalog._();

  static const List<String> names = [
    'Engineering',
    'Design',
    'Product',
    'Cloud & DevOps',
    'Quality Assurance',
    'Marketing',
    'Sales',
    'People Ops',
  ];

  /// Stable doc id for each department (collection: `departments/{id}`).
  static String docIdFor(String name) {
    switch (name) {
      case 'Engineering':
        return 'dept_engineering';
      case 'Design':
        return 'dept_design';
      case 'Product':
        return 'dept_product';
      case 'Cloud & DevOps':
        return 'dept_cloud_devops';
      case 'Quality Assurance':
        return 'dept_quality_assurance';
      case 'Marketing':
        return 'dept_marketing';
      case 'Sales':
        return 'dept_sales';
      case 'People Ops':
        return 'dept_people_ops';
      default:
        return 'dept_${name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    }
  }
}
