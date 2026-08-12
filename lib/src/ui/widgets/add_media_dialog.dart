import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:shelfy/src/models/media_item.dart';
import 'package:shelfy/src/providers/shelf_provider.dart';
import 'package:shelfy/src/theme/app_colors.dart';
import 'package:shelfy/src/ui/widgets/star_rating_input.dart';

/// Modal overlay to reserve a new piece (or edit an existing one): title,
/// genre, cover URL, rating.
class AddMediaDialog extends StatefulWidget {
  const AddMediaDialog({super.key, this.initial});

  /// The piece being edited, or null for a fresh entry.
  final MediaItem? initial;

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const AddMediaDialog(),
    );
  }

  static Future<void> showEdit(BuildContext context, MediaItem item) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddMediaDialog(initial: item),
    );
  }

  @override
  State<AddMediaDialog> createState() => _AddMediaDialogState();
}

class _AddMediaDialogState extends State<AddMediaDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late MediaCategory _category;
  late double _rating;
  late Uint8List? _coverBytes;
  bool _coverCleared = false;
  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title ?? '');
    _notesController =
        TextEditingController(text: widget.initial?.notes ?? '');
    _category = widget.initial?.category ?? MediaCategory.book;
    _rating = widget.initial?.rating ?? 3.5;
    _coverBytes = widget.initial?.coverBytes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ShelfProvider shelf = context.read<ShelfProvider>();
    final MediaItem? original = widget.initial;

    if (original == null) {
      final MediaItem? added = await shelf.addItem(
        title: _titleController.text,
        category: _category,
        coverBytes: _coverBytes,
        rating: _rating,
        notes: _notesController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      if (added != null) {
        messenger.showSnackBar(
          SnackBar(content: Text('"${added.title}" is now on your shelf.')),
        );
      }
    } else {
      final bool ok = await shelf.updateItem(
        id: original.id,
        title: _titleController.text,
        category: _category,
        coverBytes: _coverBytes,
        clearCover: _coverCleared,
        rating: _rating,
        notes: _notesController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      if (ok) {
        messenger.showSnackBar(
          SnackBar(content: Text('"${_titleController.text.trim()}" was updated.')),
        );
      }
    }
  }

  void _removeCover() => setState(() {
        _coverBytes = null;
        _coverCleared = true;
      });

  Future<void> _pickCover() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;
      final Uint8List bytes = await picked.readAsBytes();
      if (!mounted || bytes.isEmpty) return;
      if (bytes.length > 8 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('That image is over 8 MB — pick a smaller one.'),
          ),
        );
        return;
      }
      setState(() => _coverBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the photo library.')),
      );
    }
  }

  String _coverMeta(Uint8List bytes) {
    const int mb = 1024 * 1024;
    return bytes.length >= mb
        ? '${(bytes.length / mb).toStringAsFixed(1)} MB'
        : '${(bytes.length / 1024).round()} KB';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEdit ? 'Edit this piece' : 'Add to your shelf',
              style: GoogleFonts.chewy(
                fontSize: 22,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isEdit
                  ? 'Update the details of this piece.'
                  : 'Reserve a piece of your collection.',
              style: GoogleFonts.outfit(
                fontSize: 12.5,
                color: AppColors.parchment,
              ),
            ),
            const SizedBox(height: 18),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    key: const Key('add-title'),
                    controller: _titleController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'e.g. Dune',
                    ),
                    validator: (String? value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Give it a title.'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  _categorySelector(),  const SizedBox(height: 14),
                  _coverPicker(),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Text(
                        'Rating',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: AppColors.parchment,
                        ),
                      ),
                      const Spacer(),
                      StarRatingInput(
                        value: _rating,
                        onChanged: (double value) =>
                            setState(() => _rating = value),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 28,
                        child: Text(
                          _rating.toStringAsFixed(1),
                          key: const Key('add-rating-value'),
                          textAlign: TextAlign.right,
                          style: GoogleFonts.outfit(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('add-notes'),
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Private margin notes (optional)',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('add-submit'),
                    onPressed: _saving ? null : _submit,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEdit ? 'Save changes' : 'Add to your shelf'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverPicker() {
    final Uint8List? bytes = _coverBytes;
    final String caption = bytes == null
        ? 'Tap to import a JPG or PNG from your device'
        : 'Local cover · ${_coverMeta(bytes)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Cover',
          style: GoogleFonts.outfit(
            fontSize: 13,
            color: AppColors.parchment,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          key: const Key('add-import-cover'),
          borderRadius: BorderRadius.circular(14),
          onTap: _saving ? null : _pickCover,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 92,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: bytes == null
                    ? AppColors.ink.withValues(alpha: 0.4)
                    : AppColors.gilt,
                width: bytes == null ? 1.4 : 2,
              ),
              color: AppColors.canvasLiner,
            ),
            child: bytes == null
                ? _coverPlaceholder()
                : Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        ),
                      ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Material(
                          color: Colors.black.withValues(alpha: 0.55),
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: const Key('add-remove-cover'),
                            customBorder: const CircleBorder(),
                            onTap: _saving ? null : _removeCover,
                            child: const SizedBox(
                              width: 26,
                              height: 26,
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          caption,
          style: GoogleFonts.outfit(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.parchment,
          ),
        ),
      ],
    );
  }

  Widget _coverPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.photo_library_outlined, size: 22, color: AppColors.violet),
        const SizedBox(height: 6),
        Text(
          'Import cover from device',
          style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.lamp,
          ),
        ),
      ],
    );
  }

  Widget _categorySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final MediaCategory category in MediaCategory.values)
          _CategorySticker(
            category: category,
            selected: category == _category,
            onTap: () => setState(() => _category = category),
          ),
      ],
    );
  }
}

class _CategorySticker extends StatelessWidget {
  const _CategorySticker({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final MediaCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? category.pastel : AppColors.canvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? category.color
                : AppColors.ink.withValues(alpha: 0.35),
            width: selected ? 2 : 1.4,
          ),
          boxShadow: selected ? AppColors.stickerShadow : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(category.emoji, style: const TextStyle(fontSize: 15)),
            const SizedBox(width: 6),
            Text(
              category.label,
              style: GoogleFonts.outfit(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? AppColors.ink : AppColors.parchment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}