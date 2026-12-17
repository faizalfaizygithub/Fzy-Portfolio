import '../../../core/constants/app_colors.dart';
import '../domain/project.dart';

/// Project content taken from the CV.
///
/// Only list features that were actually built. To add real screenshots,
/// put them in `assets/images/projects/<id>/` (WebP preferred, portrait
/// phone ratio) and list their paths in `screenshots`.
abstract final class ProjectsLocalDataSource {
  static const projects = <Project>[
    Project(
      id: 'ealzo',
      number: '01',
      name: 'Ealzo',
      category: 'Healthcare · Doctor Booking',
      summary: 'A doctor booking application that helps users discover doctors and book appointments.',
      overview:
          'Ealzo is a doctor booking application that helps users discover doctors and book appointments. '
          'My work focused on the discovery and booking journey: finding doctors by specialty or location, '
          'booking appointments and paying for them.',
      contributions: [
        'Developed doctor discovery and appointment booking flows.',
        'Implemented doctor and specialty-based search.',
        'Integrated REST APIs.',
        'Implemented location-based doctor discovery.',
        'Developed appointment payment options.',
        'Integrated payment gateways.',
      ],
      keyFeatures: [
        'Doctor discovery',
        'Doctor & specialty search',
        'Location-based discovery',
        'Appointment booking',
        'Appointment payments',
      ],
      technologies: [
        'Flutter',
        'Dart',
        'REST APIs',
        'Location Services',
        'Razorpay / Payment Integration',
      ],
      accent: AppColors.healthcare,
      mockupKind: MockupKind.booking,
      isSpotlight: true,
      websiteUrl: 'https://landing.ealzo.com/',
      screenshots: [
        'assets/images/projects/ealzo/01_splash.jpg',
        'assets/images/projects/ealzo/02_home.jpg',
        'assets/images/projects/ealzo/03_hospital_details.jpg',
        'assets/images/projects/ealzo/04_doctor_booking.jpg',
        'assets/images/projects/ealzo/05_onboarding.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.ealzo.app',
      appStoreUrl: 'https://apps.apple.com/in/app/ealzo/id6791051663',
    ),
    Project(
      id: 'furnyshop',
      number: '02',
      name: 'Furnyshop',
      category: 'E-commerce · Furniture Shopping',
      summary: 'A furniture e-commerce application designed for smooth product browsing and shopping.',
      overview:
          'Furnyshop is a furniture e-commerce application designed to provide a smooth product browsing '
          'and shopping experience, from exploring the catalog to completing checkout.',
      contributions: [
        'Developed product catalog functionality.',
        'Implemented multi-category filtering.',
        'Developed product search.',
        'Built checkout workflows.',
        'Implemented SQLite/Hive local persistence.',
        'Integrated payment gateways.',
      ],
      keyFeatures: [
        'Product catalog',
        'Multi-category filtering',
        'Product search',
        'Checkout workflow',
        'Local persistence',
      ],
      technologies: [
        'Flutter',
        'Dart',
        'REST APIs',
        'SQLite / Hive',
        'Payment Gateway Integration',
      ],
      accent: AppColors.commerce,
      mockupKind: MockupKind.commerce,
      screenshots: [
        'assets/images/projects/furnyshop/01_splash.jpg',
        'assets/images/projects/furnyshop/02_home.jpg',
        'assets/images/projects/furnyshop/03_products.jpg',
        'assets/images/projects/furnyshop/04_filters.jpg',
        'assets/images/projects/furnyshop/05_order_confirmed.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.furnyshop.app',
      appStoreUrl: 'https://apps.apple.com/in/app/furnyshop/id6737678409',
    ),
    Project(
      id: 'mindiko',
      number: '03',
      name: 'Mindiko',
      category: 'Real-Time Communication',
      summary: 'A real-time communication application with audio and video calling capabilities.',
      overview:
          'Mindiko is a real-time communication application with audio and video calling capabilities, '
          'backed by push notifications so calls and messages reach users even when the app is in the background.',
      contributions: [
        'Developed audio/video calling functionality.',
        'Integrated Agora/WebRTC technologies.',
        'Integrated Firebase Cloud Messaging.',
        'Implemented call notifications.',
        'Supported background chat alerts.',
      ],
      keyFeatures: [
        'Audio calling',
        'Video calling',
        'Call notifications',
        'Background chat alerts',
      ],
      technologies: ['Flutter', 'Agora SDK', 'WebRTC', 'Firebase', 'FCM'],
      accent: AppColors.realtime,
      mockupKind: MockupKind.calling,
      screenshots: [
        'assets/images/projects/mindiko/01_intro.jpg',
        'assets/images/projects/mindiko/02_welcome.jpg',
        'assets/images/projects/mindiko/03_login.jpg',
        'assets/images/projects/mindiko/04_home.jpg',
        'assets/images/projects/mindiko/05_profile.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.calltalk.app',
    ),
    Project(
      id: 'washsouq',
      number: '04',
      name: 'Washsouq',
      category: 'Car Wash Booking · Saudi Arabia',
      summary: 'A car wash marketplace app to find nearby car washes, compare offers and book in advance.',
      overview:
          'Washsouq is a Saudi Arabia based car wash booking app. Customers pick their vehicle and location, '
          'find nearby car washes sorted by offers or rating, apply coupons, add extra services at checkout '
          'and manage their bookings in one place.',
      contributions: [
        'Developed nearby car wash discovery with offer and rating sorting.',
        'Built the coupons and offers flow.',
        'Implemented advance booking with time slots and add-on services.',
        'Built checkout with pay now and pay on hand options.',
        'Developed booking management with OTP, directions and calling the vendor.',
      ],
      keyFeatures: [
        'Nearby car washes',
        'Sort by offer & rating',
        'Coupons & offers',
        'Advance booking',
        'Add-on services',
        'Pay now / pay on hand',
        'Booking OTP & directions',
      ],
      technologies: [
        'Flutter',
        'Dart',
        'REST APIs',
        'Location Services',
        'Payment Gateway Integration',
      ],
      accent: AppColors.washsouq,
      mockupKind: MockupKind.booking,
      screenshots: [
        'assets/images/projects/washsouq/01_home.jpg',
        'assets/images/projects/washsouq/02_nearby_carwashes.jpg',
        'assets/images/projects/washsouq/03_offers.jpg',
        'assets/images/projects/washsouq/04_checkout_addons.jpg',
        'assets/images/projects/washsouq/05_bookings.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.washsouq.app',
      appStoreUrl: 'https://apps.apple.com/in/app/washsouq/id6751042232',
    ),
    Project(
      id: 'thumbi',
      number: '05',
      name: 'Thumbi',
      category: 'Communication · Calling App',
      summary: 'A calling application with audio and video calling.',
      overview:
          'Thumbi is a calling application that lets users talk over audio and video calls.',
      contributions: [
        'Implemented audio and video calling functionality.',
        'Integrated Agora SDK for real-time audio and video communication.',
        'Integrated Firebase Cloud Messaging (FCM) for push notifications.',
        'Implemented Firebase Remote Config for dynamic app configuration.',
        'Added background call notifications so calls still come through reliably when the app is in the background.',
        'Integrated payment gateway functionality for secure payments.',
      ],
      keyFeatures: [
        'Audio calling',
        'Video calling',
        'Push notifications',
        'Background call alerts',
        'Secure payments',
      ],
      technologies: [
        'Flutter',
        'Dart',
        'Agora SDK',
        'Firebase',
        'FCM',
        'Remote Config',
        'Payment Gateway Integration',
      ],
      accent: AppColors.thumbi,
      mockupKind: MockupKind.calling,
      screenshots: [
        'assets/images/projects/thumbi/01_welcome.jpg',
        'assets/images/projects/thumbi/02_languages.jpg',
        'assets/images/projects/thumbi/03_home.jpg',
        'assets/images/projects/thumbi/04_recharge.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl: 'https://play.google.com/store/apps/details?id=com.thumbi.app',
    ),
    Project(
      id: 'sportvince',
      number: '06',
      name: 'Sportvince',
      category: 'Sports · Turf Booking',
      summary: 'A turf booking application to discover nearby sports turfs and book time slots.',
      overview:
          'Sportvince is a turf booking application that helps users discover and book nearby sports turfs easily. '
          'Users can check available turf slots, book their preferred time slots, order refreshments, '
          'and complete payments securely through the app.',
      contributions: [
        'Developed nearby turf discovery based on the user\'s location.',
        'Implemented turf slot availability and time slot booking.',
        'Built refreshment ordering alongside turf bookings.',
        'Integrated secure online payments for bookings.',
      ],
      keyFeatures: [
        'Nearby turf discovery',
        'Turf slot booking',
        'Refreshment booking',
        'Online payments',
      ],
      technologies: [
        'Flutter',
        'Dart',
        'Location Services',
        'Payment Gateway Integration',
      ],
      accent: AppColors.sportvince,
      mockupKind: MockupKind.booking,
      screenshots: [
        'assets/images/projects/sportvince/01_get_started.jpg',
        'assets/images/projects/sportvince/02_explore_turfs.jpg',
        'assets/images/projects/sportvince/03_refreshments.jpg',
        'assets/images/projects/sportvince/04_my_bookings.jpg',
      ],
      screenshotsFramed: true,
      playStoreUrl:
          'https://play.google.com/store/apps/details?id=com.sports.sportivo_user',
      appStoreUrl: 'https://apps.apple.com/in/app/sportvince/id6692614962',
    ),
  ];
}
