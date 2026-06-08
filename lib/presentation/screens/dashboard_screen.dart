import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/account_card.dart';
import '../widgets/transaction_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FinTrack', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(authStateProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/login');
                }
              }
            },
          ),
        ],
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go('/login');
            });
            return const Center(child: CircularProgressIndicator());
          }

          final dashboardDataAsync = ref.watch(dashboardDataProvider(user.id));

          return dashboardDataAsync.when(
            data: (dashboardState) {
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(dashboardDataProvider(user.id));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Welcome back, ${user.name}',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Balance Card
                      BalanceCard(
                        totalBalance: dashboardState.totalBalance,
                        totalIncome: dashboardState.totalIncome,
                        totalExpenses: dashboardState.totalExpenses,
                      ),
                      const SizedBox(height: 24),

                      // Accounts Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'My Accounts',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push('/accounts'),
                              child: const Text('See All'),
                            ),
                          ],
                        ),
                      ),
                      if (dashboardState.accounts.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: ElevatedButton.icon(
                              onPressed: () => context.push('/add-account'),
                              icon: const Icon(Icons.add),
                              label: const Text('Add Account'),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 160,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            itemCount: dashboardState.accounts.length,
                            itemBuilder: (context, index) {
                              return SizedBox(
                                width: 280,
                                child: AccountCard(
                                  account: dashboardState.accounts[index],
                                  onTap: () => context.push('/accounts'),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Transactions Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Recent Transactions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push('/transactions'),
                              child: const Text('See All'),
                            ),
                          ],
                        ),
                      ),
                      if (dashboardState.recentTransactions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Center(
                            child: Text(
                              'No recent transactions',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dashboardState.recentTransactions.length,
                          itemBuilder: (context, index) {
                            return TransactionCard(
                              transaction: dashboardState.recentTransactions[index],
                              onTap: () {
                                // Optional: View details
                              },
                            );
                          },
                        ),
                      const SizedBox(height: 80), // Padding for FAB
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Failed to load dashboard: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Auth error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-transaction'),
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
    );
  }
}
