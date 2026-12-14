import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../../providers/coffee_provider.dart';
import '../../models/coffee_log.dart';
import 'add_coffee_log_screen.dart';

class CoffeeLogScreen extends StatefulWidget {
  const CoffeeLogScreen({super.key});

  @override
  State<CoffeeLogScreen> createState() => _CoffeeLogScreenState();
}

class _CoffeeLogScreenState extends State<CoffeeLogScreen> {
  static const _pageSize = 7;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coffee Log'), centerTitle: false),
      body: Consumer<CoffeeProvider>(
        builder: (context, provider, _) {
          if (provider.logs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.coffee_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No coffee logs yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _navigateToAddLog(context),
                    child: const Text('Add First Coffee'),
                  ),
                ],
              ),
            );
          }

          final displayLogs = provider.logs.take(_visibleCount).toList();
          final hasMore = provider.logs.length > _visibleCount;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSummaryCards(context, provider),
              const SizedBox(height: 20),
              _buildTasteRadar(context, provider),
              const SizedBox(height: 20),
              if (provider.flavourProfile.isNotEmpty) ...[
                _buildFlavourCloud(context, provider),
                const SizedBox(height: 20),
              ],
              if (provider.topBrands.length > 1) ...[
                _buildTopBrands(context, provider),
                const SizedBox(height: 20),
              ],
              Text(
                'Recent Coffees',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ...displayLogs.map((log) => _buildLogItem(context, log)),
              if (hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: TextButton(
                    onPressed: () =>
                        setState(() => _visibleCount += _pageSize),
                    child: Text(
                      'See More',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_coffee_log',
        onPressed: () => _navigateToAddLog(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _navigateToAddLog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCoffeeLogScreen()),
    );
  }

  // --- Summary Cards ---
  Widget _buildSummaryCards(BuildContext context, CoffeeProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Avg Rating',
            provider.avgRating.toStringAsFixed(1),
            Icons.star_rounded,
            Colors.amber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Coffees Tried',
            provider.totalCount.toString(),
            Icons.coffee,
            const Color(0xFF795548),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Fav Roast',
            provider.favouriteRoastLevel,
            Icons.local_fire_department,
            Colors.deepOrange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // --- Taste Radar Chart ---
  Widget _buildTasteRadar(BuildContext context, CoffeeProvider provider) {
    final theme = Theme.of(context);
    final radarData = provider.tasteRadarData;
    final labels = radarData.keys.toList();
    final values = radarData.values.toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Taste Profile', style: theme.textTheme.titleMedium),
              Icon(Icons.radar, size: 16, color: theme.colorScheme.primary),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Average across all coffees',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: RadarChart(
              RadarChartData(
                radarShape: RadarShape.polygon,
                tickCount: 5,
                ticksTextStyle: const TextStyle(fontSize: 0), // hide tick text
                tickBorderData: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                ),
                gridBorderData: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.15),
                ),
                radarBorderData: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.15),
                ),
                titlePositionPercentageOffset: 0.2,
                titleTextStyle: theme.textTheme.labelSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                getTitle: (index, angle) {
                  final label = labels[index];
                  final raw = values[index] * 5;
                  return RadarChartTitle(
                    text: '$label\n${raw.toStringAsFixed(1)}',
                  );
                },
                dataSets: [
                  RadarDataSet(
                    fillColor:
                        theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderColor: theme.colorScheme.primary,
                    borderWidth: 2,
                    entryRadius: 4,
                    dataEntries: values
                        .map((v) => RadarEntry(value: v * 5))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Flavour Cloud ---
  Widget _buildFlavourCloud(BuildContext context, CoffeeProvider provider) {
    final theme = Theme.of(context);
    final profile = provider.flavourProfile;
    final sorted = profile.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxCount =
        sorted.isNotEmpty ? sorted.first.value : 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Flavour Notes', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sorted.map((e) {
              final intensity = (e.value / maxCount).clamp(0.3, 1.0);
              return Chip(
                label: Text('${e.key} (${e.value})'),
                backgroundColor: theme.colorScheme.primaryContainer
                    .withValues(alpha: intensity),
                labelStyle: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Top Brands ---
  Widget _buildTopBrands(BuildContext context, CoffeeProvider provider) {
    final theme = Theme.of(context);
    final brands = provider.topBrands.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Brands', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          ...brands.map((b) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      b.brand,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: b.avgRating / 5.0,
                        minHeight: 8,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation(
                          _getRatingColor(b.avgRating),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${b.avgRating.toStringAsFixed(1)} ★',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- Log Item ---
  Widget _buildLogItem(BuildContext context, CoffeeLog log) {
    final dateFormat = DateFormat.yMMMd();
    final theme = Theme.of(context);

    return Slidable(
      key: ValueKey(log.id),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (context) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddCoffeeLogScreen(existingLog: log),
                ),
              );
            },
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            icon: Icons.edit,
            label: 'Edit',
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (context) async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Log?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                context.read<CoffeeProvider>().deleteLog(log.id);
              }
            },
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      log.coffeeType != null && log.coffeeType!.trim().isNotEmpty
                          ? '${log.brand} · ${log.coffeeType}'
                          : log.brand,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getRatingColor(log.rating.toDouble())
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded,
                            size: 14,
                            color: _getRatingColor(log.rating.toDouble())),
                        const SizedBox(width: 2),
                        Text(
                          '${log.rating}/5',
                          style: TextStyle(
                            color: _getRatingColor(log.rating.toDouble()),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Subtitle row
              Row(
                children: [
                  if (log.roastDate != null) ...[
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Roast: ${dateFormat.format(log.roastDate!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else ...[
                    Text(
                      dateFormat.format(log.date),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _roastColor(log.roastLevel).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.roastLevel,
                      style: TextStyle(
                        color: _roastColor(log.roastLevel),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (log.origin != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        log.origin!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
              // Cupping dimensions row
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildMiniRating('A', log.acidity, theme),
                  const SizedBox(width: 8),
                  _buildMiniRating('B', log.body, theme),
                  const SizedBox(width: 8),
                  _buildMiniRating('Bal', log.balance, theme),
                  const SizedBox(width: 8),
                  _buildMiniRating('F', log.flavour, theme),
                ],
              ),
              // Flavour notes
              if (log.flavourNotes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: log.flavourNotes.map((note) {
                    return Chip(
                      label: Text(note),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      labelStyle: const TextStyle(fontSize: 10),
                      padding: EdgeInsets.zero,
                    );
                  }).toList(),
                ),
              ],
              // Price + notes
              if (log.priceInr != null || log.notes != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (log.priceInr != null)
                      Text(
                        '₹${log.priceInr!.toStringAsFixed(0)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (log.priceInr != null && log.weightGrams != null)
                      Text(
                        ' / ${log.weightGrams}g',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const Spacer(),
                    if (log.purchaseUrl != null &&
                        log.purchaseUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _copyUrl(log.purchaseUrl!),
                        child: Icon(
                          Icons.open_in_new,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ],
              if (log.notes != null) ...[
                const SizedBox(height: 4),
                Text(
                  log.notes!,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniRating(String label, int value, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getRatingColor(double rating) {
    if (rating >= 4) return Colors.green;
    if (rating >= 3) return Colors.amber;
    return Colors.red;
  }

  Color _roastColor(String level) {
    switch (level) {
      case 'Light':
        return const Color(0xFFC8A951);
      case 'Medium':
        return const Color(0xFF8B6914);
      case 'Medium-Dark':
        return const Color(0xFF5D4037);
      case 'Dark':
        return const Color(0xFF3E2723);
      default:
        return const Color(0xFF795548);
    }
  }

  void _copyUrl(String url) {
    Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Purchase URL copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
