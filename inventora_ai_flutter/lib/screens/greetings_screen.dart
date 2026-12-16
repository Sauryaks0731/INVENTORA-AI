import 'package:flutter/material.dart';
import '../client.dart';

class GreetingsScreen extends StatefulWidget {
  final Future<void> Function()? onSignOut;

  const GreetingsScreen({super.key, this.onSignOut});

  @override
  State<GreetingsScreen> createState() => _GreetingsScreenState();
}

class _GreetingsScreenState extends State<GreetingsScreen> {
  int selectedIndex = 0;

  final TextEditingController _chatController = TextEditingController();

  bool _isLoading = false;
  String? _aiResponse;
  String? _aiError;

  final List<String> menuItems = [
    'Dashboard',
    'AI Assistant',
    'Inventory',
    'Analytics',
    'Settings',
  ];

  final List<IconData> menuIcons = [
    Icons.dashboard_rounded,
    Icons.auto_awesome,
    Icons.inventory_2_rounded,
    Icons.analytics_rounded,
    Icons.settings_rounded,
  ];

  Future<void> _sendToAI() async {
    final idea = _chatController.text.trim();

    if (idea.isEmpty || _isLoading) return;

    setState(() {
      _isLoading = true;
      _aiResponse = null;
      _aiError = null;
    });

    try {
      final response = await client.greeting.generateIdea(idea);

      if (!mounted) return;

      setState(() {
        _aiResponse = response;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _aiError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'INVENTORA AI',
          style: TextStyle(
            color: Color(0xFF243B70),
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          const Icon(Icons.notifications_none, color: Color(0xFF243B70)),
          const SizedBox(width: 16),
          if (widget.onSignOut != null)
            IconButton(
              onPressed: widget.onSignOut,
              icon: const Icon(Icons.logout),
              tooltip: 'Sign out',
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 850;

          return Row(
            children: [
              if (isDesktop)
                Container(
                  width: 230,
                  color: Colors.white,
                  child: _buildSidebar(),
                ),
              Expanded(child: _buildContent(isDesktop)),
            ],
          );
        },
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 850
          ? NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
              destinations: List.generate(
                menuItems.length,
                (index) => NavigationDestination(
                  icon: Icon(menuIcons[index]),
                  label: menuItems[index],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildSidebar() {
    return Column(
      children: [
        const SizedBox(height: 25),
        const Text(
          'SMART BUSINESS',
          style: TextStyle(
            color: Colors.blueGrey,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 25),
        ...List.generate(menuItems.length, (index) {
          final selected = selectedIndex == index;

          return ListTile(
            selected: selected,
            selectedTileColor: const Color(0xFFEAF0FF),
            leading: Icon(
              menuIcons[index],
              color: selected ? const Color(0xFF3457D5) : Colors.blueGrey,
            ),
            title: Text(
              menuItems[index],
              style: TextStyle(
                color: selected ? const Color(0xFF3457D5) : Colors.blueGrey,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            onTap: () {
              setState(() => selectedIndex = index);
            },
          );
        }),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'INVENTORA AI\nSmart Inventory Management',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 30 : 16),
      child: [
        _buildDashboard(isDesktop),
        _buildAIChat(),
        _buildInventory(),
        _buildAnalytics(),
        _buildSettings(),
      ][selectedIndex],
    );
  }

  Widget _buildDashboard(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome to INVENTORA AI 👋',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Color(0xFF243B70),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your intelligent business management dashboard.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _metricCard(
              'Total Products',
              '1,248',
              Icons.inventory_2,
              Colors.blue,
            ),
            _metricCard(
              'Total Sales',
              '₹2,45,800',
              Icons.currency_rupee,
              Colors.green,
            ),
            _metricCard('Low Stock', '18', Icons.warning_amber, Colors.orange),
            _metricCard(
              'Total Orders',
              '356',
              Icons.shopping_cart,
              Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 30),
        _sectionTitle('Business Overview'),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: _cardDecoration(),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your business at a glance',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'INVENTORA AI helps you manage products, '
                'monitor stock, track business performance '
                'and make smarter decisions.',
                style: TextStyle(color: Colors.blueGrey, height: 1.6),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFF3457D5)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI-powered business management',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        _sectionTitle('Quick Actions'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _actionButton('Open AI Assistant', Icons.auto_awesome, 1),
            _actionButton('Manage Inventory', Icons.inventory, 2),
            _actionButton('View Analytics', Icons.analytics, 3),
          ],
        ),
      ],
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF243B70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIChat() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('INVENTORA AI Assistant'),
        const SizedBox(height: 10),
        const Text(
          'Your intelligent business assistant.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 55,
                color: Color(0xFF3457D5),
              ),
              const SizedBox(height: 15),
              const Text(
                'Hello! I am INVENTORA AI.',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ask me about your inventory, sales and business.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey),
              ),
              const SizedBox(height: 25),

              TextField(
                controller: _chatController,
                onSubmitted: (_) => _sendToAI(),
                style: const TextStyle(
                  color: Color(0xFF243B70),
                  fontSize: 16,
                ),
                cursorColor: Color(0xFF3457D5),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFEAF0FF),
                  hintText: 'Type your question here...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF7183A8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 18,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF9BB4F5),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF3457D5),
                      width: 2,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFF3457D5)),
                    onPressed: _isLoading ? null : _sendToAI,
                  ),
                ),
              ),

              if (_isLoading) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
                const SizedBox(height: 10),
                const Text('INVENTORA AI is thinking...'),
              ],
              if (_aiResponse != null) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    _aiResponse!,
                    style: const TextStyle(height: 1.6),
                  ),
                ),
              ],
              if (_aiError != null) ...[
                const SizedBox(height: 20),
                Text(
                  _aiError!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInventory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Inventory Management'),
        const SizedBox(height: 8),
        const Text(
          'Monitor your products and stock levels.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 20),
        _inventoryRow(
          'Total Products',
          '1,248',
          Icons.inventory_2,
          Colors.blue,
        ),
        _inventoryRow('In Stock', '1,120', Icons.check_circle, Colors.green),
        _inventoryRow('Low Stock', '18', Icons.warning, Colors.orange),
        _inventoryRow('Out of Stock', '10', Icons.remove_circle, Colors.red),
      ],
    );
  }

  Widget _inventoryRow(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalytics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Business Analytics'),
        const SizedBox(height: 18),
        _inventoryRow(
          'Total Revenue',
          '₹2,45,800',
          Icons.trending_up,
          Colors.green,
        ),
        _inventoryRow('Total Orders', '356', Icons.shopping_bag, Colors.blue),
        _inventoryRow(
          'Average Order Value',
          '₹690',
          Icons.currency_rupee,
          Colors.purple,
        ),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: _cardDecoration(),
          child: const Text(
            'Detailed sales charts and AI business insights '
            'will be connected in the next development stage.',
            style: TextStyle(color: Colors.blueGrey, height: 1.6),
          ),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Settings'),
        const SizedBox(height: 18),
        _inventoryRow('Account Settings', 'Manage', Icons.person, Colors.blue),
        _inventoryRow(
          'Notifications',
          'Manage',
          Icons.notifications,
          Colors.orange,
        ),
        _inventoryRow('Security', 'Manage', Icons.security, Colors.green),
        if (widget.onSignOut != null)
          ElevatedButton.icon(
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.bold,
        color: Color(0xFF243B70),
      ),
    );
  }

  Widget _actionButton(String title, IconData icon, int destination) {
    return OutlinedButton.icon(
      onPressed: () {
        setState(() => selectedIndex = destination);
      },
      icon: Icon(icon),
      label: Text(title),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
