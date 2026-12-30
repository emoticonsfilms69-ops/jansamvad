import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/case_record.dart';
import '../services/supabase_service.dart';

class VolunteerHomeScreen extends StatefulWidget {
  const VolunteerHomeScreen({super.key});

  @override
  State<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> {
  late Future<List<CaseRecord>> _cases;

  SupabaseService get _service => SupabaseService(Supabase.instance.client);

  @override
  void initState() {
    super.initState();
    _cases = _service.fetchCases();
  }

  void _reload() => setState(() => _cases = _service.fetchCases());

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
  }

  Future<void> _openNewCase() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => _NewCaseScreen(service: _service)),
    );
    if (submitted == true) _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('My cases'),
          actions: [
            IconButton(
              tooltip: 'Sign out',
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openNewCase,
          icon: const Icon(Icons.add),
          label: const Text('New case'),
        ),
        body: RefreshIndicator(
          onRefresh: () async => _reload(),
          child: FutureBuilder<List<CaseRecord>>(
            future: _cases,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return ListView(
                  children: [
                    const SizedBox(height: 100),
                    Center(child: Text('Could not load cases: ${snapshot.error}')),
                    Center(
                      child: TextButton(
                        onPressed: _reload,
                        child: const Text('Retry'),
                      ),
                    ),
                  ],
                );
              }
              final cases = snapshot.data ?? const <CaseRecord>[];
              if (cases.isEmpty) {
                return ListView(
                  children: const [
                    SizedBox(height: 120),
                    Center(child: Text('No cases yet. Add the first case.')),
                  ],
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: cases.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final record = cases[index];
                  return Card(
                    child: ListTile(
                      title: Text(record.citizenName),
                      subtitle: Text(
                        '${record.category} · ${record.village}\n${record.issue}',
                      ),
                      isThreeLine: true,
                      trailing: Text(record.status),
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
}

class _NewCaseScreen extends StatefulWidget {
  const _NewCaseScreen({required this.service});

  final SupabaseService service;

  @override
  State<_NewCaseScreen> createState() => _NewCaseScreenState();
}

class _NewCaseScreenState extends State<_NewCaseScreen> {
  static const _categories = [
    'ration',
    'pension',
    'ayushman',
    'civic',
    'electricity',
    'aadhaar',
    'voter',
    'bank',
    'pan',
    'education',
    'employment',
    'other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _villageController = TextEditingController();
  final _issueController = TextEditingController();
  String _category = _categories.first;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _villageController.dispose();
    _issueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await widget.service.submitCase(
        citizenName: _nameController.text.trim(),
        village: _villageController.text.trim(),
        issue: _issueController.text.trim(),
        category: _category,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not save case: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Register case')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Do not enter Aadhaar, bank account, PIN, or OTP details.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Citizen name',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _villageController,
                decoration: const InputDecoration(
                  labelText: 'Village / ward',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _issueController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Issue summary',
                  border: OutlineInputBorder(),
                ),
                validator: _required,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save case'),
              ),
            ],
          ),
        ),
      );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;
}
