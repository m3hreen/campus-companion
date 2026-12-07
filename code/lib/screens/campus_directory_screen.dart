import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/campus_location.dart';

import 'package:latlong2/latlong.dart';

import 'campus_map_screen.dart';

// Displays campus locations with search, category filters and saved favourites.
class CampusDirectoryScreen extends StatefulWidget {
  const CampusDirectoryScreen({super.key});

  // Creates the mutable state associated with the campus directory screen.
  @override
  State<CampusDirectoryScreen> createState() => _CampusDirectoryScreenState();
}

class _CampusDirectoryScreenState extends State<CampusDirectoryScreen> {
  // --------------------------------------------------
  // SEARCH AND FILTER STATE
  // --------------------------------------------------

  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  bool _showFavoritesOnly = false;
  // false = locations shown as a list, true = locations shown as a grid.
  bool _gridView = false;

  // Location names identify favourites in the bundled directory.
  final Set<String> _favorites = {};

  // Initializes the screen and loads previously saved favourites.
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Releases the search controller when the screen is removed.
  @override
  void dispose() {
    // Release the controller when this screen is removed.
    _searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // FAVOURITES STORAGE
  // --------------------------------------------------

  // Retrieves the saved favourite location names from local storage.
  Future<void> _loadFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<String> savedFavorites =
        prefs.getStringList('campus_favorites') ?? [];

    // The screen may have closed while storage was loading.
    if (!mounted) return;

    setState(() {
      _favorites.addAll(savedFavorites);
    });
  }

  // Adds or removes a location from favourites and saves the updated list.
  Future<void> _toggleFavorite(String name) async {
    // Update the visible heart and favourites filter immediately.
    setState(() {
      if (_favorites.contains(name)) {
        _favorites.remove(name);
      } else {
        _favorites.add(name);
      }
    });

    // Store names so favourites remain available after restarting.
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('campus_favorites', _favorites.toList());
  }

  // --------------------------------------------------
  // CAMPUS DIRECTORY DATA
  // --------------------------------------------------

  // Bundled locations remain searchable without an internet connection.
  // Opening Google Maps requires an external application or browser.
  final List<CampusLocation> _locations = [
    CampusLocation(
      name: 'Ontario Tech Library (LIB)',
      description:
          'A multi-floor library with individual and group study spaces.',
      address: 'Ontario Tech Library, 2000 Simcoe St N, Oshawa, ON L1G 0C5',
      category: 'Study',
      icon: Icons.local_library,
      point: LatLng(43.9458, -78.8974),
    ),
    CampusLocation(
      name: 'Business and IT Building (BIT, formerly UB)',
      description:
          'Academic building with classrooms, lecture halls and study areas.',
      address:
          'Business and Information Technology Building (UB), '
          '20 Founders Dr, Oshawa, ON L1G 0C5',
      category: 'Buildings',
      icon: Icons.business,
      point: LatLng(43.94516, -78.89610),
    ),
    CampusLocation(
      name: 'Science Building (SCI, formerly UA)',
      description: 'Science classrooms, laboratories and student study spaces.',
      address:
          'Science Building (UA), '
          '31 Avenue of Champions, Oshawa, ON L1G 0C5',
      category: 'Buildings',
      icon: Icons.science,
      point: LatLng(43.9445, -78.8964),
    ),
    CampusLocation(
      name: 'Shawenjigewining Hall (SHA)',
      description: 'Student services, study areas and student support.',
      address:
          'Shawenjigewining Hall, '
          '40 Founders Dr, Oshawa, ON L1H 7K4',
      category: 'Buildings',
      icon: Icons.people,
      point: LatLng(43.9462, -78.8966),
    ),
    CampusLocation(
      name: 'Energy Research Centre (ERC)',
      description: 'Academic building with classrooms and research spaces.',
      address:
          'Energy Research Centre (ERC), '
          '30 Founders Dr, Oshawa, ON L1G 0C8',
      category: 'Buildings',
      icon: Icons.bolt,
      point: LatLng(43.94563, -78.89634),
    ),
    CampusLocation(
      name: 'Student Learning Centre',
      description:
          'Academic support, peer tutoring and writing support '
          'in Shawenjigewining Hall, 2nd floor',
      address:
          'Shawenjigewining Hall, '
          '40 Founders Dr, Oshawa, ON L1H 7K4',
      category: 'Services',
      icon: Icons.school,
      point: LatLng(43.9462, -78.8966),
    ),
    CampusLocation(
      name: 'Hunter’s Kitchen',
      description: 'Food and dining located in the Business and IT Building.',
      address:
          'Business and Information Technology Building (UB), '
          '20 Founders Dr, Oshawa, ON L1G 0C5',
      category: 'Food',
      icon: Icons.restaurant,
      point: LatLng(43.94516, -78.89610),
    ),
    CampusLocation(
      name: 'Tim Hortons (SHA)',
      description: 'Coffee and refreshments in Shawenjigewining Hall.',
      address:
          'Shawenjigewining Hall, '
          '40 Founders Dr, Oshawa, ON L1H 7K4',
      category: 'Food',
      icon: Icons.coffee,
      point: LatLng(43.9462, -78.8966),
    ),
    CampusLocation(
      name: 'Study Spaces',
      description:
          'Private and open individual/group study spaces '
          'in Energy Research Centre.',
      address:
          'Energy Research Centre (ERC), '
          '30 Founders Dr, Oshawa, ON L1G 0C8',
      category: 'Study',
      icon: Icons.local_library,
      point: LatLng(43.94563, -78.89634),
    ),
    // ADDITIONAL FOOD LOCATIONS

    CampusLocation(
      name: 'Subway',
      description: 'Sandwiches, wraps, salads and other quick meals.',
      address: 'Science Building, First Floor, Oshawa, ON',
      category: 'Food',
      icon: Icons.fastfood,
      point: LatLng(43.9445, -78.8964),
    ),

    CampusLocation(
      name: 'Al Dente',
      description: 'Italian-inspired pasta bowls and lunch options.',
      address: 'Science Building, First Floor, Oshawa, ON',
      category: 'Food',
      icon: Icons.restaurant,
      point: LatLng(43.9445, -78.8964),
    ),

    CampusLocation(
      name: 'Aisle 24',
      description: 'A 24-hour convenience store offering snacks, meals and everyday essentials.',
      address: 'Adjacent to North Oshawa Campus Library, Oshawa, ON',
      category: 'Food',
      icon: Icons.shopping_basket,
      point: LatLng(43.9458, -78.8974),
    ),
    // ADDITIONAL CAMPUS BUILDINGS

    CampusLocation(
      name: 'Software and Informatics Research Centre (SIR)',
      description: 'Classrooms, computing laboratories, research spaces and the Office of the Registrar.',
      address: '40 Conlin Road, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.computer,
      point: LatLng(43.94784, -78.89911),
    ),

    CampusLocation(
      name: 'Automotive Centre of Excellence (ACE)',
      description:
          'Automotive research, innovation and advanced testing facilities.',
      address: '60 Founders Drive, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.directions_car,
      point: LatLng(43.94556, -78.89910),
    ),

    CampusLocation(
      name: 'OPG Engineering Building (ENG)',
      description: 'Engineering classrooms, laboratories and academic offices.',
      address: '60 Founders Drive, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.engineering,
      point: LatLng(43.94583, -78.89827),
    ),

    CampusLocation(
      name: 'Clean Energy Research Laboratory (CER)',
      description:
          'Research laboratories focused on clean energy technologies.',
      address: '90 Founders Drive, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.science,
      point: LatLng(43.94658, -78.90029),
    ),

    CampusLocation(
      name: 'Campus Recreation and Wellness Centre (CRWC)',
      description: 'Fitness centre, gymnasiums, indoor track and recreational facilities.',
      address: '21 Avenue of Champions, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.fitness_center,
      point: LatLng(43.94406, -78.89864),
    ),

    CampusLocation(
      name: 'Campus Ice Centre (CIC)',
      description: 'Ice rinks for hockey, skating and recreational activities.',
      address: 'Campus Ice Centre, North Oshawa Campus, Oshawa, ON',
      category: 'Buildings',
      icon: Icons.sports_hockey,
      point: LatLng(43.9507, -78.8983),
    ),
    // ADDITIONAL STUDENT SERVICES

    CampusLocation(
      name: 'Office of the Registrar',
      description:
          'Support with course registration, academic records and enrolment.',
      address: 'Software and Informatics Research Centre, 40 Conlin Road, Oshawa, ON',
      category: 'Services',
      icon: Icons.assignment,
      point: LatLng(43.94784, -78.89911),
    ),

    CampusLocation(
      name: 'Campus Store',
      description:
          'University merchandise, school supplies and course materials.',
      address: 'Energy Research Centre, 30 Founders Drive, Oshawa, ON',
      category: 'Services',
      icon: Icons.shopping_bag,
      point: LatLng(43.94563, -78.89634),
    ),

    CampusLocation(
      name: 'Brilliant Catalyst',
      description: 'Entrepreneurship, innovation, mentorship and startup support for students.',
      address: 'Energy Research Centre, 30 Founders Drive, Oshawa, ON',
      category: 'Services',
      icon: Icons.lightbulb,
      point: LatLng(43.94563, -78.89634),
    ),

    CampusLocation(
      name: 'Mukwa’s Den',
      description: 'A welcoming space offering Indigenous student resources, cultural connections and support.',
      address: 'Shawenjigewining Hall, 40 Founders Drive, Oshawa, ON',
      category: 'Services',
      icon: Icons.groups,
      point: LatLng(43.9462, -78.8966),
    ),

    CampusLocation(
      name: 'Campus Health and Wellness Centre',
      description: 'Medical, counselling and wellness support for students.',
      address: 'Campus Recreation and Wellness Centre, Room G1030, Oshawa, ON',
      category: 'Services',
      icon: Icons.local_hospital,
      point: LatLng(43.94406, -78.89864),
    ),
  ];

  // --------------------------------------------------
  // COMBINED FILTERING
  // --------------------------------------------------

  // Returns locations matching the current search, category and favourites filters.
  List<CampusLocation> get _filteredLocations {
    final String query = _searchController.text.toLowerCase();

    // Build a filtered list without changing the original directory.
    return _locations.where((location) {
      final bool matchesSearch =
          location.name.toLowerCase().contains(query) ||
          location.description.toLowerCase().contains(query) ||
          location.address.toLowerCase().contains(query);

      final bool matchesCategory =
          _selectedCategory == 'All' || location.category == _selectedCategory;

      final bool matchesFavorites =
          !_showFavoritesOnly || _favorites.contains(location.name);

      // A location must match every active filter.
      return matchesSearch && matchesCategory && matchesFavorites;
    }).toList();
  }

  // Navigates to the campus map and focuses on the selected location.
  void _openMaps(CampusLocation location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CampusMapScreen(locations: _locations, initialLocation: location),
      ),
    );
  }

  // --------------------------------------------------
  // OPEN LOCATION DETAILS
  // --------------------------------------------------

  // Opens the details page and passes the favourite and map actions to it.
  void _openDetails(CampusLocation location) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CampusLocationDetails(
          location: location,
          isFavorite: _favorites.contains(location.name),
          onFavoriteChanged: () {
            _toggleFavorite(location.name);
          },
          onOpenMaps: () => _openMaps(location),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // LOCATION TILE (USED BY BOTH LIST AND GRID)
  // --------------------------------------------------

  // Builds a location tile in either list or grid layout.
  Widget _buildLocationTile(CampusLocation location, {required bool grid}) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isFavorite = _favorites.contains(location.name);

    // The heart button is the same in the list and the grid.
    final Widget heartButton = IconButton(
      tooltip: isFavorite ? 'Remove favourite' : 'Save favourite',
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
      onPressed: () {
        _toggleFavorite(location.name);
      },
    );

    // LIST LAYOUT: this is your original row.
    if (!grid) {
      return Card(
        child: ListTile(
          leading: CircleAvatar(child: Icon(location.icon)),
          title: Text(
            location.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(location.category), Text(location.address)],
          ),
          isThreeLine: true,
          trailing: heartButton,
          onTap: () => _openDetails(location),
        ),
      );
    }

    // GRID LAYOUT: icon and heart on top, name and category below.
    return Card(
      // The grid already spaces the tiles, so remove the card's own margin.
      margin: EdgeInsets.zero,

      // Clip so the tap ripple stays inside the rounded corners.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(location),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top row: building icon on the left, heart on the right.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(child: Icon(location.icon)),
                  heartButton,
                ],
              ),

              // Bottom: name, category and address, like the list row.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Category, same as the list.
                  Text(location.category, style: textTheme.bodyMedium),
                  const SizedBox(height: 2),

                  // Address in smaller, softer text. Limited to 3 lines
                  // so long addresses don't overflow the tile.
                  Text(
                    location.address,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD DIRECTORY SCREEN
  // --------------------------------------------------

  // Builds the directory interface, including search, filters and results.
  @override
  Widget build(BuildContext context) {
    const List<String> categories = [
      'All',
      'Study',
      'Food',
      'Buildings',
      'Services',
    ];

    // Calculate once per build instead of filtering again for each row.
    final List<CampusLocation> visibleLocations = _filteredLocations;

    // Choose what to show in the results area: a message, a grid or a list.
    Widget results;

    if (visibleLocations.isEmpty) {
      results = const Center(child: Text('No locations found.'));
    } else if (_gridView) {
      // Grid: two tiles per row.
      results = GridView.count(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,

        // Width divided by height of each tile. Lower = taller tiles.
        childAspectRatio: 0.95,

        // Build one grid tile for every location that passed the filters.
        children: [
          for (final CampusLocation location in visibleLocations)
            _buildLocationTile(location, grid: true),
        ],
      );
    } else {
      // List: same as before, one row per location.
      results = ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: visibleLocations.length,
        itemBuilder: (context, index) {
          return _buildLocationTile(visibleLocations[index], grid: false);
        },
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Campus Directory',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Find buildings, study spaces, food and services.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.map),
                  label: const Text('View Campus Map'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CampusMapScreen(locations: _locations),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),
              // Rebuild the list whenever the search text changes.
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search campus locations...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Horizontal scrolling keeps category choices accessible.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),

              // Combine this option with the selected category and search.
              // Favorites filter on the left, List/Grid toggle on the right.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Combine this option with the selected category and search.
                  FilterChip(
                    label: const Text('Favorites only'),
                    avatar: const Icon(Icons.favorite),
                    selected: _showFavoritesOnly,
                    onSelected: (value) {
                      setState(() {
                        _showFavoritesOnly = value;
                      });
                    },
                  ),

                  // Icon-only toggle so it fits on small screens.
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.view_list_outlined),
                        tooltip: 'List view',
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.grid_view_outlined),
                        tooltip: 'Grid view',
                      ),
                    ],
                    selected: {_gridView},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _gridView = selection.first;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Give the results list the remaining space on the screen.
        Expanded(child: results),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            'Campus directory • Interactive campus map',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// Shows one location and sends favourite/Maps actions to the directory.
class CampusLocationDetails extends StatefulWidget {
  const CampusLocationDetails({
    super.key,
    required this.location,
    required this.isFavorite,
    required this.onFavoriteChanged,
    required this.onOpenMaps,
  });

  final CampusLocation location;
  final bool isFavorite;
  final VoidCallback onFavoriteChanged;
  final VoidCallback onOpenMaps;

  // Creates the mutable state associated with the location details page.
  @override
  State<CampusLocationDetails> createState() => _CampusLocationDetailsState();
}

class _CampusLocationDetailsState extends State<CampusLocationDetails> {
  late bool _isFavorite;

  // Initializes the local favourite status using the value passed by the directory.
  @override
  void initState() {
    super.initState();

    // Start with the favourite status passed from the directory.
    _isFavorite = widget.isFavorite;
  }

  // Builds the location details page with its description, address and actions.
  @override
  Widget build(BuildContext context) {
    final CampusLocation location = widget.location;

    return Scaffold(
      appBar: AppBar(
        title: Text(location.name),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove favourite' : 'Save favourite',
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () {
              // Refresh this route's heart and update the parent's saved set.
              setState(() {
                _isFavorite = !_isFavorite;
              });

              widget.onFavoriteChanged();
            },
          ),
        ],
      ),

      // Allow scrolling on small screens and with larger system text.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              location.icon,
              size: 60,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              location.name,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Chip(label: Text(location.category)),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(location.description),
            const SizedBox(height: 24),
            const Text(
              'Address',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(location.address),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: location.point != null ? widget.onOpenMaps : null,
                icon: const Icon(Icons.map),
                label: const Text('View on Campus Map'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}