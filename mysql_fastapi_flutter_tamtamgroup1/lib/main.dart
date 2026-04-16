import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'User Directory',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4FD9)),
        scaffoldBackgroundColor: const Color(0xFFF5F4F8),
      ),
      home: const UsersPage(),
    );
  }
}

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List users = [];
  List filteredUsers = [];
  bool isLoading = true;
  String selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> filters = ['All', 'Male', 'Female'];

  @override
  void initState() {
    super.initState();
    fetchUsers();
    _searchController.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchUsers() async {
    if (!isLoading) setState(() => isLoading = true);
    try {
      final url = Uri.parse("http://127.0.0.1:8000/users");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          users = json.decode(response.body);
          isLoading = false;
        });
        _applyFilter();
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredUsers = users.where((user) {
        final name = (user['name'] ?? '').toLowerCase();
        final gender = (user['gender'] ?? '').toLowerCase();
        final matchesSearch = name.contains(query);
        final matchesGender =
            selectedFilter == 'All' || gender == selectedFilter.toLowerCase();
        return matchesSearch && matchesGender;
      }).toList();
    });
  }

  Color _avatarBgColor(String gender) {
    if (gender.toLowerCase() == 'male') return const Color(0xFFE6F1FB);
    if (gender.toLowerCase() == 'female') return const Color(0xFFFBEAF0);
    return const Color(0xFFEEEDFE);
  }

  Color _avatarTextColor(String gender) {
    if (gender.toLowerCase() == 'male') return const Color(0xFF0C447C);
    if (gender.toLowerCase() == 'female') return const Color(0xFF72243E);
    return const Color(0xFF3C3489);
  }

  Color _badgeBgColor(String gender) => _avatarBgColor(gender);
  Color _badgeTextColor(String gender) => _avatarTextColor(gender);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Directory',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: const Color(0xFFF5F4F8),
        surfaceTintColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12, width: 0.5),
              ),
              child: Text(
                '${filteredUsers.length} members',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      color: const Color(0xFFF5F4F8),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12, width: 0.5),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                hintText: 'Search by name…',
                hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
                prefixIcon: Icon(Icons.search, size: 18, color: Colors.black38),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final isActive = selectedFilter == filters[i];
                return GestureDetector(
                  onTap: () {
                    setState(() => selectedFilter = filters[i]);
                    _applyFilter();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFFEEEDFE)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive
                            ? const Color(0xFFAFA9EC)
                            : Colors.black12,
                        width: 0.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      filters[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isActive
                            ? const Color(0xFF3C3489)
                            : Colors.black54,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (filteredUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              users.isEmpty ? 'No users found' : 'No results',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500]),
            ),
            const SizedBox(height: 6),
            Text(
              users.isEmpty
                  ? 'Pull down to refresh'
                  : 'Try a different search or filter',
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchUsers,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: filteredUsers.length,
        itemBuilder: (context, index) {
          final user = filteredUsers[index];
          final String name = user['name'] ?? 'Unknown';
          final String gender = user['gender'] ?? 'Unknown';
          final String initials = name.trim().split(' ').length > 1
              ? '${name.trim().split(' ').first[0]}${name.trim().split(' ').last[0]}'.toUpperCase()
              : name.isNotEmpty
                  ? name[0].toUpperCase()
                  : '?';

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: Colors.black.withOpacity(0.07), width: 0.5),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: _avatarBgColor(gender),
                child: Text(
                  initials,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: _avatarTextColor(gender),
                  ),
                ),
              ),
              title: Text(
                name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _badgeBgColor(gender),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        gender,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _badgeTextColor(gender),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              trailing: Icon(Icons.chevron_right_rounded,
                  color: Colors.grey[300], size: 20),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}