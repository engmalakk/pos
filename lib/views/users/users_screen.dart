import 'package:flutter/material.dart';
import 'package:pos_app/services/database/db_helper.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<Map<String, dynamic>> users = [];
  final TextEditingController userCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  String selectedRole = 'cashier';
  int? editingUserId;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final db = await initDatabase();
    final result = await db.query('users', orderBy: 'id DESC');
    setState(() => users = result);
  }

  Future<void> saveUser() async {
    if (userCtrl.text.isEmpty || passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final db = await initDatabase();
    final data = {
      'username': userCtrl.text.trim(),
      'password': passCtrl.text.trim(),
      'role': selectedRole,
    };

    try {
      if (editingUserId == null) {
        await db.insert('users', data);
      } else {
        await db.update(
          'users',
          data,
          where: 'id = ?',
          whereArgs: [editingUserId],
        );
      }

      _clearForm();
      Navigator.pop(context);
      loadUsers();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(editingUserId == null 
              ? 'User added successfully' 
              : 'User updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearForm() {
    userCtrl.clear();
    passCtrl.clear();
    selectedRole = 'cashier';
    editingUserId = null;
  }

  Future<void> deleteUser(int id) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1D2136),
        title: const Text(
          'Delete User',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this user?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final db = await initDatabase();
              await db.delete(
                'users',
                where: 'id = ?',
                whereArgs: [id],
              );
              loadUsers();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void showUserDialog({Map<String, dynamic>? user}) {
    if (user != null) {
      userCtrl.text = user['username'];
      passCtrl.text = user['password'];
      selectedRole = user['role'];
      editingUserId = user['id'];
    } else {
      _clearForm();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1D2136),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          editingUserId == null ? 'Create New User' : 'Update User',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(userCtrl, 'Username', Icons.person),
              const SizedBox(height: 15),
              _buildTextField(passCtrl, 'Password', Icons.lock, isPass: true),
              const SizedBox(height: 15),
              _buildRoleDropdown(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _clearForm();
              Navigator.pop(context);
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: saveUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Save User'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        title: const Text(
          'USER MANAGEMENT',
          style: TextStyle(letterSpacing: 1.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        onPressed: () => showUserDialog(),
        label: const Text("New User"),
        icon: const Icon(Icons.person_add),
      ),
      body: users.isEmpty
          ? const Center(
              child: Text(
                'No Users Registered',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                return _buildUserCard(u);
              },
            ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> u) {
    bool isAdmin = u['role'] == 'admin';
    bool isCurrentUser = u['username'] == 'admin' && u['role'] == 'admin';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1D2136),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAdmin
              ? Colors.amber.withOpacity(0.2)
              : Colors.blue.withOpacity(0.2),
          child: Icon(
            isAdmin ? Icons.admin_panel_settings : Icons.person,
            color: isAdmin ? Colors.amber : Colors.blueAccent,
          ),
        ),
        title: Text(
          u['username'],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Role: ${u['role'].toString().toUpperCase()}',
          style: TextStyle(
            color: isAdmin ? Colors.amberAccent : Colors.white60,
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_note, color: Colors.blueAccent),
              onPressed: () => showUserDialog(user: u),
            ),
            IconButton(
              icon: Icon(
                Icons.delete_sweep,
                color: isCurrentUser ? Colors.grey : Colors.redAccent,
              ),
              onPressed: isCurrentUser
                  ? null
                  : () => deleteUser(u['id']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isPass = false,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: isPass,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: Colors.blueAccent, size: 20),
        filled: true,
        fillColor: const Color(0xFF0A0E21),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E21),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedRole,
          isExpanded: true,
          dropdownColor: const Color(0xFF1D2136),
          style: const TextStyle(color: Colors.white),
          items: ['admin', 'cashier', 'manager', 'viewer'].map((role) {
            IconData icon;
            Color color;
            
            switch (role) {
              case 'admin':
                icon = Icons.admin_panel_settings;
                color = Colors.amber;
                break;
              case 'cashier':
                icon = Icons.point_of_sale;
                color = Colors.blueAccent;
                break;
              case 'manager':
                icon = Icons.manage_accounts;
                color = Colors.green;
                break;
              default:
                icon = Icons.visibility;
                color = Colors.grey;
            }
            
            return DropdownMenuItem(
              value: role,
              child: Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 10),
                  Text(role.toUpperCase()),
                ],
              ),
            );
          }).toList(),
          onChanged: (v) => setState(() => selectedRole = v!),
        ),
      ),
    );
  }
}