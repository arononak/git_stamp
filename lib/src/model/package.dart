// Copyright © 2024 Aron Onak. All rights reserved.
// Licensed under the MIT license.
// If you have any feedback, please contact me at arononak@gmail.com

/// The model used to store [Package] list.
///
/// Stores information about your Flutter project's pub packages.
class Packages {
  final List<Package>? packages;

  /// Creates an instance of [Packages].
  ///
  /// All fields optional.
  Packages({this.packages});

  /// Creates an instance of [Packages].
  ///
  /// Requires json map.
  factory Packages.fromJson(Map<String, dynamic> json) {
    final packagesJson = json['packages'];
    if (packagesJson is! List) return Packages(packages: const []);

    return Packages(
      packages: packagesJson
          .whereType<Map>()
          .map(
            (item) => Package.fromJson(
                item.map((key, value) => MapEntry('$key', value))),
          )
          .toList(),
    );
  }
}

/// The model used to store information about the [Package].
///
/// Stores information about your Flutter project's pub single package.
class Package {
  /// Package name.
  ///
  /// Example: `git_stamp`.
  final String? package;

  /// Type of package.
  ///
  ///  * direct     - `dependencies` section.
  ///  * dev        - `dev_dependencies` section,
  ///  * transitive - Used indirectly by the sections above.
  final String? kind;

  final bool? isDiscontinued;

  final bool? isCurrentRetracted;

  final bool? isCurrentAffectedByAdvisory;

  /// Current version of the package being used.
  final Version? current;

  final Version? upgradable;

  final Version? resolvable;

  /// The latest possible version of the package available at the time of compilation.
  final Version? latest;

  /// Creates an instance of [Package].
  ///
  /// All fields optional.
  Package({
    this.package,
    this.kind,
    this.isDiscontinued,
    this.isCurrentRetracted,
    this.isCurrentAffectedByAdvisory,
    this.current,
    this.upgradable,
    this.resolvable,
    this.latest,
  });

  /// Creates an instance of [Package].
  ///
  /// Requires json map.
  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      package: json['package'] is String ? json['package'] as String : null,
      kind: json['kind'] is String ? json['kind'] as String : null,
      isDiscontinued: json['isDiscontinued'] is bool
          ? json['isDiscontinued'] as bool
          : null,
      isCurrentRetracted: json['isCurrentRetracted'] is bool
          ? json['isCurrentRetracted'] as bool
          : null,
      isCurrentAffectedByAdvisory: json['isCurrentAffectedByAdvisory'] is bool
          ? json['isCurrentAffectedByAdvisory'] as bool
          : null,
      current: Version.fromJson(json['current']),
      upgradable: Version.fromJson(json['upgradable']),
      resolvable: Version.fromJson(json['resolvable']),
      latest: Version.fromJson(json['latest']),
    );
  }
}

/// The model used to store information about the package [Version].
///
/// Stores information about your Flutter project's pub single package version.
class Version {
  /// Example: '5.6.0'.
  final String? version;

  /// Creates an instance of [Version].
  ///
  /// All fields optional.
  Version({this.version});

  /// Creates an instance of [Version].
  ///
  /// Requires json map.
  factory Version.fromJson(Object? json) {
    if (json is! Map) return Version();
    final value = json['version'];
    return Version(version: value is String ? value : null);
  }
}
