import 'package:carwash/app/core/constants/app_string_lists.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/data/models/service_model.dart';
import 'package:carwash/app/data/models/washer_model.dart';

class BookingCatalogSeedData {
  /// Returns fallback quick services for local development.
  static List<ServiceModel> quickServices() {
    return <ServiceModel>[
      ServiceModel(
        id: 'service-basic',
        name: AppStringLists.quickServiceNames[0],
        price: 638,
        iconKey: 'foam',
        description: 'Exterior and rinse',
      ),
      ServiceModel(
        id: 'service-detail',
        name: AppStringLists.quickServiceNames[1],
        price: 8439,
        iconKey: 'spray',
        description: 'Complete detailing',
      ),
      ServiceModel(
        id: 'service-interior',
        name: AppStringLists.quickServiceNames[2],
        price: 418,
        iconKey: 'seat',
        description: 'Cabin refresh',
      ),
      ServiceModel(
        id: 'service-premium',
        name: AppStringLists.quickServiceNames[3],
        price: 2439,
        iconKey: 'shine',
        description: 'Full care package',
      ),
    ];
  }

  /// Returns fallback washer cards for local development.
  static List<WasherModel> washers() {
    return const <WasherModel>[
      WasherModel(
        id: 'washer-1',
        name: 'Sank Wask',
        subtitle: 'Greenbar Washers',
        rating: 4.8,
        badges: <String>['Bakro', 'Reieowls'],
        colorSeed: 'emerald',
        latitude: 40.758,
        longitude: -73.9855,
      ),
      WasherModel(
        id: 'washer-2',
        name: 'Hsiwd Iazr',
        subtitle: 'Fast arrival',
        rating: 4.7,
        badges: <String>['Baivo'],
        colorSeed: 'ocean',
        latitude: 40.7614,
        longitude: -73.9776,
      ),
      WasherModel(
        id: 'washer-3',
        name: 'Polite Name',
        subtitle: 'Trusted and punctual',
        rating: 4.9,
        badges: <String>['ETNA'],
        colorSeed: 'gold',
        latitude: 40.7498,
        longitude: -73.9876,
      ),
    ];
  }

  /// Returns fallback packages for local development.
  static List<PackageModel> packages() {
    return <PackageModel>[
      PackageModel(
        id: 'basic',
        name: AppStrings.basic,
        price: 799,
        description: 'Exterior wash',
        features: AppStringLists.extraServiceNames.sublist(0, 3),
        isFeatured: false,
      ),
      PackageModel(
        id: 'standard',
        name: AppStrings.standard,
        price: 1499,
        description: 'Interior vacuum window clean',
        features: AppStringLists.extraServiceNames.sublist(3, 5),
        isFeatured: true,
      ),
      PackageModel(
        id: 'premium',
        name: AppStrings.premium,
        price: 2499,
        description: 'Full detail wax tire shine',
        features: AppStringLists.extraServiceNames.sublist(3, 6),
        isFeatured: false,
      ),
    ];
  }
}
