/// Spacing constants matching Mothership Angular app
/// Based on rem values from SCSS (1rem = 16px)
class AppSpacing {
  // Base spacing unit (equivalent to 1rem)
  static const double unit = 16.0;
  
  // Micro spacing
  static const double xs = 4.0;      // 0.25rem
  static const double sm = 8.0;      // 0.5rem
  
  // Standard spacing (matching your SCSS)
  static const double md = 16.0;     // 1rem
  static const double lg = 24.0;     // 1.5rem
  static const double xl = 32.0;     // 2rem
  static const double xxl = 48.0;    // 3rem
  
  // Component-specific spacing
  static const double cardPadding = 24.0;         // 1.5rem (from your dashboard cards)
  static const double sectionSpacing = 32.0;      // 2rem (between major sections)
  static const double itemSpacing = 16.0;         // 1rem (between list items)
  
  // Layout spacing
  static const double screenPadding = 24.0;       // 1.5rem (main container padding)
  static const double headerHeight = 60.0;        // Standard app bar height
  static const double navItemSpacing = 12.0;      // 0.75rem (nav item spacing)
  
  // Interactive element spacing
  static const double buttonPadding = 16.0;       // 1rem
  static const double inputPadding = 12.0;        // 0.75rem
  static const double iconSpacing = 8.0;          // 0.5rem
} 