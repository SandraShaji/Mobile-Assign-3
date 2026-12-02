import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/category_header.dart';
import '../widgets/order_plan_card.dart';

/// Finds the plan for a date and lists all plans, newest first.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  DateTime _queryDate = DateUtils.dateOnly(DateTime.now());
  bool _hasSearched = false;
  OrderPlan? _queryResult;
  List<OrderPlan> _plans = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _db.changes.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    _db.changes.removeListener(_reload);
    super.dispose();
  }

  /// Reloads the list (and re-runs the last query) after any database change.
  Future<void> _reload() async {
    final plans = await _db.getOrderPlans();
    final result = _hasSearched
        ? await _db.getOrderPlanByDate(_queryDate)
        : null;
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _queryResult = result;
      _loading = false;
    });
  }

  /// Picks a date and immediately queries the database for its plan.
  Future<void> _pickAndSearch() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    _queryDate = DateUtils.dateOnly(picked);
    await _search();
  }

  /// Runs the "plan for a given date" query.
  Future<void> _search() async {
    final result = await _db.getOrderPlanByDate(_queryDate);
    if (!mounted) return;
    setState(() {
      _hasSearched = true;
      _queryResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const CategoryHeader(title: 'Find plan by date'),
        _buildQueryBar(),
        if (_hasSearched) _buildQueryResult(),
        CategoryHeader(title: 'All order plans (${_plans.length})'),
        if (_plans.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No order plans saved yet.')),
          )
        else
          for (final plan in _plans) OrderPlanCard(plan: plan),
      ],
    );
  }

  Widget _buildQueryBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('queryDateButton'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: Colors.white,
              ),
              onPressed: _pickAndSearch,
              icon: const Icon(Icons.calendar_month),
              label: Text(formatDisplayDate(_queryDate)),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            key: const Key('searchButton'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: _search,
            icon: const Icon(Icons.search),
            label: const Text('Search'),
          ),
        ],
      ),
    );
  }

  /// Shows the plan found for the queried date, or a "not found" message.
  Widget _buildQueryResult() {
    final result = _queryResult;
    if (result != null) {
      return OrderPlanCard(plan: result);
    }
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.search_off),
        title: const Text('No order plan found'),
        subtitle: Text('Nothing saved for ${formatDisplayDate(_queryDate)}.'),
      ),
    );
  }
}
