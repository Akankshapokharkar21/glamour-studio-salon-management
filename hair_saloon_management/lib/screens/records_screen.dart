import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/field_spec.dart';
import '../widgets/empty_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
class RecordsScreen extends StatelessWidget {
  final String title;
  final String collection;
  final IconData icon;
  final List<FieldSpec> fields;

  const RecordsScreen({
    super.key,
    required this.title,
    required this.collection,
    required this.icon,
    required this.fields,
  });

  CollectionReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection(collection);

  String get _userId =>
    FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _openForm(
    BuildContext context, {
    DocumentSnapshot<Map<String, dynamic>>? document,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RecordFormDialog(
        title: title,
        fields: fields,
        collectionRef: _ref,
        document: document,
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Record saved successfully'),
        ),
      );
    }
  }

  Future<void> _delete(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete record?'),
        content: const Text(
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _ref.doc(id).delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record deleted successfully'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Delete failed: $e'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _ref
    .where('userId', isEqualTo: _userId)
    .orderBy('createdAt', descending: true)
    .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Unable to load $title.\n${snapshot.error}'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: brand),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        return Scaffold(
          backgroundColor: canvas,
          body: SafeArea(
            child: Column(
              children: [
                // Header section
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF8B5E3C),
                        Color(0xFF5D3A27),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: brand
                        ,
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Manage your ${title.toLowerCase()}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Record count
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                  child: Row(
                    children: [
                      const Text(
                        'All Records',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3E3028),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8D8C8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${docs.length} Records',
                          style: const TextStyle(
                            color: Color(0xFF8B5E3C),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Records list
                Expanded(
                  child: docs.isEmpty
                      ? EmptyState(
                          icon: icon,
                          title: 'No $title yet',
                          subtitle:
                              'Tap the button below to add your first record.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            4,
                            16,
                            100,
                          ),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final doc = docs[index];
                            final data = doc.data();

                            final primary = _primaryText(data);

                            final secondary = fields
                                .skip(1)
                                .map(
                                  (f) => '${f.label}: ${data[f.key] ?? '-'}',
                                )
                                .take(2)
                                .join('  •  ');

                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFEDE5DE),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha:0.035),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 15,
                                ),
                                child: Row(
                                  children: [
                                    // Record icon
                                    Container(
                                      height: 48,
                                      width: 48,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF2E8DF),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        icon,
                                        color: brand,
                                        size: 23,
                                      ),
                                    ),

                                    const SizedBox(width: 13),

                                    // Record details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            primary,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF382B24),
                                            ),
                                          ),
                                          const SizedBox(height: 7),
                                          Text(
                                            secondary.isEmpty
                                                ? 'No additional details'
                                                : secondary,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              height: 1.5,
                                              color: Color(0xFF81766F),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Edit and delete menu
                                    PopupMenuButton<String>(
                                      icon: const Icon(
                                        Icons.more_vert,
                                        color: Color(0xFF8B817A),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _openForm(
                                            context,
                                            document: doc,
                                          );
                                        } else if (value == 'delete') {
                                          _delete(context, doc.id);
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit_outlined,
                                                size: 19,
                                                color: Color(0xFF8B5E3C),
                                              ),
                                              SizedBox(width: 10),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_outline,
                                                size: 19,
                                                color: Colors.red,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Add record button
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            backgroundColor: brand,
            foregroundColor: Colors.white,
            elevation: 4,
            icon: const Icon(Icons.add),
            label: Text(
              'Add ${title.endsWith('s') ? title.substring(0, title.length - 1) : title}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  String _primaryText(Map<String, dynamic> data) {
    for (final key in [
      'name',
      'customerName',
      'serviceName',
      'title',
    ]) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return title.substring(
      0,
      title.length - (title.endsWith('s') ? 1 : 0),
    );
  }
}

class _RecordFormDialog extends StatefulWidget {
  final String title;
  final List<FieldSpec> fields;
  final CollectionReference<Map<String, dynamic>> collectionRef;
  final DocumentSnapshot<Map<String, dynamic>>? document;

  const _RecordFormDialog({
    required this.title,
    required this.fields,
    required this.collectionRef,
    this.document,
  });

  @override
  State<_RecordFormDialog> createState() => _RecordFormDialogState();
}

class _RecordFormDialogState extends State<_RecordFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      final existing = widget.document?.data()?[field.key];
      _controllers[field.key] = TextEditingController(
        text: existing?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

 Future<void> _save() async {
  if (_formKey.currentState?.validate() != true) {
    return;
  }

  final currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please login again.'),
      ),
    );
    return;
  }

  setState(() {
    _isSaving = true;
  });

  try {
    final data = <String, dynamic>{};

    for (final field in widget.fields) {
      final value = _controllers[field.key]!.text.trim();

      data[field.key] = field.numeric
          ? (value.isEmpty ? 0.0 : double.parse(value))
          : value;
    }

    // Associate record with the logged-in account
    data['userId'] = currentUser.uid;

    data['updatedAt'] = FieldValue.serverTimestamp();

    if (widget.document == null) {
      data['createdAt'] = FieldValue.serverTimestamp();

      await widget.collectionRef.add(data);
    } else {
      await widget.collectionRef
          .doc(widget.document!.id)
          .update(data);
    }

    if (!mounted) return;

    Navigator.of(context).pop(true);
  } catch (e) {
    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Save failed: $e'),
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.document == null
            ? 'Add ${widget.title} record'
            : 'Edit ${widget.title} record',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.fields.map((field) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[field.key],
                    keyboardType: field.key == 'phone'
                        ? TextInputType.phone
                        : field.numeric
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                              )
                            : field.key == 'email'
                                ? TextInputType.emailAddress
                                : TextInputType.text,
                    decoration: InputDecoration(
                      labelText: field.label,
                      hintText: field.hint,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';

                      if (field.required && text.isEmpty) {
                        return 'This field is required';
                      }

                      if (field.key == 'name' ||
                          field.key == 'customerName') {
                        if (text.isNotEmpty &&
                            !RegExp(
                              r"^[A-Za-z][A-Za-z .'-]*$",
                            ).hasMatch(text)) {
                          return 'Enter a valid name';
                        }
                      }

                      if (field.key == 'phone') {
                        if (text.isNotEmpty &&
                            !RegExp(r'^[0-9]{10}$').hasMatch(text)) {
                          return 'Phone number must contain exactly 10 digits';
                        }
                      }

                      if (field.key == 'email') {
                        if (text.isNotEmpty &&
                            !RegExp(
                              r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
                            ).hasMatch(text)) {
                          return 'Enter a valid email address';
                        }
                      }

                      if (field.numeric &&
                          text.isNotEmpty &&
                          double.tryParse(text) == null) {
                        return 'Enter a valid number';
                      }

                      return null;
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
                  Navigator.of(context).pop(false);
                },
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: brand,
          ),
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
