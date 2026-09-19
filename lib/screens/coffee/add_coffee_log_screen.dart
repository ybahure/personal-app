import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/coffee_provider.dart';
import '../../models/coffee_log.dart';

/// Common flavour-note suggestions for the chip input.
const _defaultFlavourSuggestions = [
  'Chocolate',
  'Nutty',
  'Fruity',
  'Floral',
  'Caramel',
  'Citrus',
  'Berry',
  'Spicy',
  'Earthy',
  'Smoky',
  'Honey',
  'Vanilla',
  'Toffee',
  'Woody',
  'Herbal',
  'Tropical',
  'Wine-like',
  'Buttery',
];

const _roastLevels = ['Light', 'Medium', 'Medium-Dark', 'Dark'];

class AddCoffeeLogScreen extends StatefulWidget {
  final CoffeeLog? existingLog;

  const AddCoffeeLogScreen({super.key, this.existingLog});

  @override
  State<AddCoffeeLogScreen> createState() => _AddCoffeeLogScreenState();
}

class _AddCoffeeLogScreenState extends State<AddCoffeeLogScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _brandController;
  late TextEditingController _originController;
  late TextEditingController _priceController;
  late TextEditingController _weightController;
  late TextEditingController _storeController;
  late TextEditingController _urlController;
  late TextEditingController _notesController;

  late String _roastLevel;
  late List<String> _flavourNotes;
  late int _rating;
  late int _acidity;
  late int _body;
  late int _balance;
  late int _flavour;

  bool get _isEditing => widget.existingLog != null;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    _brandController = TextEditingController(text: log?.brand ?? '');
    _originController = TextEditingController(text: log?.origin ?? '');
    _priceController = TextEditingController(
      text: log?.priceInr != null ? log!.priceInr!.toStringAsFixed(0) : '',
    );
    _weightController = TextEditingController(
      text: log?.weightGrams?.toString() ?? '',
    );
    _storeController = TextEditingController(text: log?.storeName ?? '');
    _urlController = TextEditingController(text: log?.purchaseUrl ?? '');
    _notesController = TextEditingController(text: log?.notes ?? '');
    _roastLevel = log?.roastLevel ?? 'Medium';
    _flavourNotes = List.from(log?.flavourNotes ?? []);
    _rating = log?.rating ?? 3;
    _acidity = log?.acidity ?? 3;
    _body = log?.body ?? 3;
    _balance = log?.balance ?? 3;
    _flavour = log?.flavour ?? 3;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _originController.dispose();
    _priceController.dispose();
    _weightController.dispose();
    _storeController.dispose();
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.read<CoffeeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Coffee Log' : 'New Coffee Log'),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- Brand ---
            _buildAutocompleteField(
              controller: _brandController,
              label: 'Brand *',
              hint: 'e.g. Blue Tokai',
              suggestions: provider.allBrands,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Brand is required' : null,
            ),
            const SizedBox(height: 16),

            // --- Origin ---
            _buildAutocompleteField(
              controller: _originController,
              label: 'Origin',
              hint: 'e.g. Ethiopia Sidamo',
              suggestions: provider.allOrigins,
            ),
            const SizedBox(height: 20),

            // --- Roast Level ---
            Text('Roast Level', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: _roastLevels
                  .map(
                    (level) => ButtonSegment(
                      value: level,
                      label: Text(
                        level,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )
                  .toList(),
              selected: {_roastLevel},
              onSelectionChanged: (v) => setState(() => _roastLevel = v.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 24),

            // --- Flavour Notes ---
            Text('Flavour Notes', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            _buildFlavourNoteChips(theme),
            const SizedBox(height: 24),

            // --- Ratings Section ---
            Text('Ratings', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildStarRatingRow('Overall', _rating, (v) => setState(() => _rating = v)),
            const SizedBox(height: 8),
            _buildStarRatingRow('Acidity', _acidity, (v) => setState(() => _acidity = v),
                subtitle: 'Low → High'),
            const SizedBox(height: 8),
            _buildStarRatingRow('Body', _body, (v) => setState(() => _body = v),
                subtitle: 'Light → Full'),
            const SizedBox(height: 8),
            _buildStarRatingRow('Balance', _balance, (v) => setState(() => _balance = v),
                subtitle: 'Poor → Excellent'),
            const SizedBox(height: 8),
            _buildStarRatingRow('Flavour', _flavour, (v) => setState(() => _flavour = v),
                subtitle: 'Weak → Rich'),
            const SizedBox(height: 24),

            // --- Purchase Details ---
            Text('Purchase Details', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price (₹)',
                      prefixText: '₹ ',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(
                      labelText: 'Weight (g)',
                      suffixText: 'g',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _storeController,
              decoration: const InputDecoration(
                labelText: 'Store Name',
                hintText: 'e.g. Blue Tokai Website',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Purchase URL',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Any additional thoughts...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // --- Save ---
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Update' : 'Save'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildAutocompleteField({
    required TextEditingController controller,
    required String label,
    String? hint,
    List<String> suggestions = const [],
    String? Function(String?)? validator,
  }) {
    return Autocomplete<String>(
      optionsBuilder: (textEditingValue) {
        if (textEditingValue.text.isEmpty) return const Iterable.empty();
        return suggestions.where(
          (s) => s.toLowerCase().contains(textEditingValue.text.toLowerCase()),
        );
      },
      onSelected: (v) => controller.text = v,
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        // Sync initial value
        if (textController.text.isEmpty && controller.text.isNotEmpty) {
          textController.text = controller.text;
        }
        // Keep controllers in sync
        textController.addListener(() => controller.text = textController.text);
        return TextFormField(
          controller: textController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
          validator: validator,
          onFieldSubmitted: (_) => onFieldSubmitted(),
        );
      },
    );
  }

  Widget _buildFlavourNoteChips(ThemeData theme) {
    // Combine default suggestions and any custom notes already added
    final allSuggestions = {
      ..._defaultFlavourSuggestions,
      ..._flavourNotes,
    }.toList()
      ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: allSuggestions.map((note) {
            final selected = _flavourNotes.contains(note);
            return FilterChip(
              label: Text(note),
              selected: selected,
              onSelected: (v) {
                setState(() {
                  if (v) {
                    _flavourNotes.add(note);
                  } else {
                    _flavourNotes.remove(note);
                  }
                });
              },
              showCheckmark: true,
              selectedColor: theme.colorScheme.primaryContainer,
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        // Custom note input
        SizedBox(
          height: 40,
          child: TextField(
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Add custom note…',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              final trimmed = value.trim();
              if (trimmed.isNotEmpty && !_flavourNotes.contains(trimmed)) {
                setState(() => _flavourNotes.add(trimmed));
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStarRatingRow(
    String label,
    int currentValue,
    ValueChanged<int> onChanged, {
    String? subtitle,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                )),
                if (subtitle != null)
                  Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  )),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: List.generate(5, (i) {
                final starValue = i + 1;
                return GestureDetector(
                  onTap: () => onChanged(starValue),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(
                      starValue <= currentValue
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: starValue <= currentValue
                          ? Colors.amber
                          : theme.colorScheme.outline,
                      size: 32,
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CoffeeProvider>();
    final price = _priceController.text.trim().isNotEmpty
        ? double.tryParse(_priceController.text.trim())
        : null;
    final weight = _weightController.text.trim().isNotEmpty
        ? int.tryParse(_weightController.text.trim())
        : null;

    if (_isEditing) {
      final updated = widget.existingLog!.copyWith(
        brand: _brandController.text.trim(),
        origin: _originController.text.trim().isEmpty
            ? null
            : _originController.text.trim(),
        roastLevel: _roastLevel,
        flavourNotes: _flavourNotes,
        rating: _rating,
        acidity: _acidity,
        body: _body,
        balance: _balance,
        flavour: _flavour,
        priceInr: price,
        weightGrams: weight,
        storeName: _storeController.text.trim().isEmpty
            ? null
            : _storeController.text.trim(),
        purchaseUrl: _urlController.text.trim().isEmpty
            ? null
            : _urlController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
      provider.updateLog(updated);
    } else {
      provider.addLog(
        brand: _brandController.text.trim(),
        origin: _originController.text.trim().isEmpty
            ? null
            : _originController.text.trim(),
        roastLevel: _roastLevel,
        flavourNotes: _flavourNotes,
        rating: _rating,
        acidity: _acidity,
        body: _body,
        balance: _balance,
        flavour: _flavour,
        priceInr: price,
        weightGrams: weight,
        storeName: _storeController.text.trim().isEmpty
            ? null
            : _storeController.text.trim(),
        purchaseUrl: _urlController.text.trim().isEmpty
            ? null
            : _urlController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
    }
    Navigator.pop(context);
  }
}
