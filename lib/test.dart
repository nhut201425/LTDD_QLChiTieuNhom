//ONLY FOR TESTING
import 'package:app_ql_chi_tieu_nhom/models/nhom.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/nhom_provider.dart';

class GroupListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final groups = groupProvider.groups;

    return Scaffold(
      appBar: AppBar(title: Text('Group List')),
      body: groups.isEmpty
          ? Center(child: Text('No groups found.'))
          : ListView.builder(
              itemCount: groups.length,
              itemBuilder: (context, index) {
                Groups group = groups[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${group.id ?? "?"}')),
                  title: Text(group.name),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // For testing: Add a dummy group
          await groupProvider.addGroup(Groups(name: 'Group ${groups.length + 1}'));
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
