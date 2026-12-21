import 'dart:convert';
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
  bool _isImageLoading = false;

  String? _aiResponse;
  String? _aiError;
  String? _aiImageBase64;
  String? _aiImageError;

  final List<Map<String, String>> savedInventions = [];

  static const Color background = Color(0xFF090E1C);
  static const Color surface = Color(0xFF111A2E);
  static const Color blue = Color(0xFF647CFF);
  static const Color purple = Color(0xFF9B70FF);
  static const Color muted = Color(0xFF929DB5);

  final List<Map<String, dynamic>> menuItems = [
    {'title': 'Home', 'icon': Icons.grid_view_rounded},
    {'title': 'Create Invention', 'icon': Icons.auto_awesome_rounded},
    {'title': 'Saved Inventions', 'icon': Icons.bookmark_rounded},
    {'title': 'Explore Ideas', 'icon': Icons.explore_rounded},
    {'title': 'Settings', 'icon': Icons.settings_rounded},
  ];

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _sendToAI() async {
    final idea = _chatController.text.trim();

    if (idea.isEmpty || _isLoading || _isImageLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _isImageLoading = false;
      _aiResponse = null;
      _aiError = null;
      _aiImageBase64 = null;
      _aiImageError = null;
    });

    try {
      final response = await client.greeting.generateIdea(idea);

      if (!mounted) return;

      setState(() {
        _aiResponse = response;
        _isLoading = false;
        _isImageLoading = true;
      });

      try {
        final image = await client.greeting.generatePrototypeImage(
          _productName(),
          _getVisualDescription(),
        );

        if (!mounted) return;

        setState(() {
          _aiImageBase64 = _normaliseBase64(image);
          _isImageLoading = false;
          _aiImageError = null;
        });
      } catch (e) {
        if (!mounted) return;

        setState(() {
          _aiImageError = e.toString();
          _isImageLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _aiError = e.toString();
        _isLoading = false;
        _isImageLoading = false;
      });
    }
  }

  String _normaliseBase64(String value) {
    var cleaned = value.trim();

    if (cleaned.contains(',')) {
      cleaned = cleaned.split(',').last;
    }

    return cleaned.replaceAll(RegExp(r'\s+'), '');
  }

  List<Map<String, String>> _getSections() {
    if (_aiResponse == null) return [];

    final sections = <Map<String, String>>[];
    final lines = _aiResponse!.split('\n');

    String heading = '';
    final content = <String>[];

    for (final line in lines) {
      final trimmed = line.trim();
      final isHeading = RegExp(r'^#{1,3}\s+').hasMatch(trimmed);

      if (isHeading) {
        if (heading.isNotEmpty) {
          sections.add({
            'heading': heading,
            'content': content.join('\n').trim(),
          });
        }

        heading = trimmed.replaceFirst(RegExp(r'^#{1,3}\s+'), '').trim();
        content.clear();
      } else if (heading.isNotEmpty) {
        content.add(line);
      }
    }

    if (heading.isNotEmpty) {
      sections.add({
        'heading': heading,
        'content': content.join('\n').trim(),
      });
    }

    return sections;
  }

  String _cleanText(String value) {
    return value
        .replaceAll(RegExp(r'[*#`]'), '')
        .replaceAll(RegExp(r'^\s*[-•]\s*'), '')
        .replaceAll(RegExp(r'^\s*\d+[\.\)]\s*'), '')
        .trim();
  }

  String _extractField(List<String> names) {
    if (_aiResponse == null) return '';

    for (final name in names) {
      final pattern = RegExp(
        r'(?:#{1,3}\s*)?(?:\*{1,2})?' +
            RegExp.escape(name) +
            r'(?:\*{1,2})?\s*[:\-]?\s*(?:\n\s*)?([^\n]+)',
        caseSensitive: false,
      );

      final match = pattern.firstMatch(_aiResponse!);

      if (match != null) {
        final result = _cleanText(match.group(1) ?? '');

        if (result.isNotEmpty) return result;
      }
    }

    return '';
  }

  String _productName() {
    final extracted = _extractField([
      'PRODUCT NAME',
      'INVENTION NAME',
      'PRODUCT TITLE',
      'NAME OF INVENTION',
    ]);

    if (extracted.isNotEmpty) return extracted;

    for (final section in _getSections()) {
      final heading = section['heading']!.toUpperCase();

      if (heading.contains('PRODUCT NAME') ||
          heading.contains('INVENTION NAME')) {
        final lines = section['content']!
            .split('\n')
            .where((line) => line.trim().isNotEmpty)
            .toList();

        if (lines.isNotEmpty) return _cleanText(lines.first);
      }
    }

    return 'Your New Invention';
  }

  String _getTagline() {
    final extracted = _extractField(['TAGLINE', 'SLOGAN']);

    if (extracted.isNotEmpty) return extracted;

    for (final section in _getSections()) {
      if (section['heading']!.toUpperCase().contains('TAGLINE')) {
        return _cleanText(section['content']!);
      }
    }

    return 'Turning problems into possibilities.';
  }

  String _getVisualDescription() {
    for (final section in _getSections()) {
      final heading = section['heading']!.toUpperCase();

      if (heading.contains('PRODUCT VISUAL DESCRIPTION') ||
          heading.contains('VISUAL DESCRIPTION')) {
        return section['content']!.trim();
      }
    }

    final extracted = _extractField([
      'PRODUCT VISUAL DESCRIPTION',
      'VISUAL DESCRIPTION',
    ]);

    if (extracted.isNotEmpty) return extracted;

    return _aiResponse ?? '';
  }

  void _saveInvention() {
    if (_aiResponse == null) return;

    setState(() {
      savedInventions.insert(0, {
        'title': _productName(),
        'problem': _chatController.text.trim(),
        'response': _aiResponse!,
        'image': _aiImageBase64 ?? '',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invention saved for this session!'),
        backgroundColor: blue,
      ),
    );
  }

  void _openGenerator(String? idea) {
    setState(() {
      selectedIndex = 1;

      if (idea != null) {
        _chatController.text = idea;
        _aiResponse = null;
        _aiError = null;
        _aiImageBase64 = null;
        _aiImageError = null;
        _isImageLoading = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        return Scaffold(
          backgroundColor: background,
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(),
              Expanded(
                child: Column(
                  children: [
                    _buildTopBar(isDesktop),
                    Expanded(child: _buildContent(isDesktop)),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildBottomNavigation(),
        );
      },
    );
  }

  Widget _logo() {
    return Container(
      height: 43,
      width: 43,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: const LinearGradient(colors: [blue, purple]),
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: 24,
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      decoration: const BoxDecoration(
        color: Color(0xFF0D1426),
        border: Border(right: BorderSide(color: Color(0xFF202B43))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _logo(),
                const SizedBox(width: 12),
                const Text(
                  'INVENTORA AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              'IMAGINE. CREATE. INNOVATE.',
              style: TextStyle(color: muted, fontSize: 9, letterSpacing: 1.4),
            ),
          ),
          const SizedBox(height: 38),
          const Padding(
            padding: EdgeInsets.only(left: 23, bottom: 12),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: muted,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          ...List.generate(menuItems.length, (index) {
            final item = menuItems[index];
            final active = selectedIndex == index;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => selectedIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: active
                        ? const Color(0xFF293B78)
                        : Colors.transparent,
                    border: active
                        ? Border.all(color: blue.withOpacity(0.4))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item['icon'],
                        color: active ? Colors.white : muted,
                        size: 20,
                      ),
                      const SizedBox(width: 13),
                      Text(
                        item['title'],
                        style: TextStyle(
                          color: active ? Colors.white : muted,
                          fontSize: 13,
                          fontWeight: active
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: const Color(0xFF202B50),
              border: Border.all(color: blue.withOpacity(0.3)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_rounded, color: Color(0xFFFFD166)),
                SizedBox(height: 10),
                Text(
                  'Think beyond limits.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Every great invention starts with a problem.',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF202B43))),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            _logo(),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              menuItems[selectedIndex]['title'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF192442),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: blue.withOpacity(0.25)),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: Color(0xFF65DDA5), size: 8),
                SizedBox(width: 7),
                Text(
                  'AI Workspace',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 13),
          const CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFF27365C),
            child: Icon(Icons.person, color: Colors.white, size: 19),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return NavigationBar(
      backgroundColor: surface,
      indicatorColor: blue.withOpacity(0.25),
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        setState(() => selectedIndex = index);
      },
      destinations: menuItems.map((item) {
        return NavigationDestination(
          icon: Icon(item['icon']),
          label: item['title'],
        );
      }).toList(),
    );
  }

  Widget _buildContent(bool isDesktop) {
    switch (selectedIndex) {
      case 0:
        return _buildHome(isDesktop);
      case 1:
        return _buildCreateInvention();
      case 2:
        return _buildSavedInventions();
      case 3:
        return _buildExploreIdeas();
      case 4:
        return _buildSettings();
      default:
        return _buildHome(isDesktop);
    }
  }

  Widget _buildHome(bool isDesktop) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF253E83),
                  Color(0xFF32285F),
                  Color(0xFF171F3C),
                ],
              ),
              border: Border.all(color: blue.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '✨ YOUR AI INNOVATION STUDIO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Big problems.\nBrilliant inventions.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Turn everyday problems into extraordinary invention ideas with AI.',
                  style: TextStyle(
                    color: Color(0xFFD1D9F5),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 25),
                ElevatedButton.icon(
                  onPressed: () => _openGenerator(null),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Create an Invention'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF273A83),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 17,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _sectionTitle('Your Innovation Space', '🚀'),
          const SizedBox(height: 15),
          GridView.count(
            crossAxisCount: isDesktop ? 3 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 13,
            mainAxisSpacing: 13,
            childAspectRatio: isDesktop ? 1.8 : 1.15,
            children: [
              _statCard(
                'Ideas Saved',
                '${savedInventions.length}',
                Icons.bookmark_rounded,
                purple,
              ),
              _statCard(
                'AI Assistant',
                'Ready',
                Icons.auto_awesome_rounded,
                const Color(0xFF50BCEB),
              ),
              _statCard(
                'Innovation',
                'Unlimited',
                Icons.rocket_launch_rounded,
                const Color(0xFFFFBD65),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _sectionTitle('Start With A Problem', '💡'),
          const SizedBox(height: 15),
          _problemCard(
            'Hostel Problems',
            'Think of smarter solutions for everyday hostel life.',
            Icons.hotel_rounded,
            const Color(0xFF55B7F2),
            'Hostel mein baarish ke time kapde sukhane ki problem solve karo.',
          ),
          _problemCard(
            'Environment',
            'Create ideas for a cleaner and greener world.',
            Icons.eco_rounded,
            const Color(0xFF5BD69A),
            'Plastic waste ko reuse karne ka ek naya invention banao.',
          ),
          _problemCard(
            'Daily Life',
            'Make ordinary tasks easier through innovation.',
            Icons.lightbulb_rounded,
            const Color(0xFFFFC36C),
            'Ghar mein electricity save karne ka smart solution banao.',
          ),
        ],
      ),
    );
  }

  Widget _buildCreateInvention() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'What problem should we solve?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Describe a real-life problem. Let AI imagine an invention.',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 25),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: _decoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.edit_note_rounded, color: blue),
                        SizedBox(width: 9),
                        Text(
                          'DESCRIBE YOUR PROBLEM',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _chatController,
                      maxLines: 5,
                      minLines: 4,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Example: Hostel mein baarish ke time kapde sukhane ki problem...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF7886A5),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0B1325),
                        contentPadding: const EdgeInsets.all(16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: Color(0xFF293958),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(color: blue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading || _isImageLoading
                            ? null
                            : _sendToAI,
                        icon: _isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome_rounded),
                        label: Text(
                          _isLoading
                              ? 'Creating your invention...'
                              : 'Generate Invention ✨',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 19),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              if (_isLoading) _loadingCard(),
              if (_aiError != null) _errorCard(_aiError!),
              if (_aiResponse != null) _resultCard(),
              if (_aiResponse == null && _aiError == null && !_isLoading)
                _emptyState(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultCard() {
    final sections = _getSections();

    final otherSections = sections.where((section) {
      final heading = section['heading']!.toUpperCase();
      return !heading.contains('PRODUCT NAME') &&
          !heading.contains('INVENTION NAME') &&
          !heading.contains('TAGLINE');
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF283F80),
                Color(0xFF35275F),
                Color(0xFF151E36),
              ],
            ),
            border: Border.all(color: blue.withOpacity(0.55)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Color(0xFFFFD166)),
                  SizedBox(width: 8),
                  Text(
                    'YOUR NEW INVENTION',
                    style: TextStyle(
                      color: Color(0xFFDCE5FF),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.check_circle, color: Color(0xFF65DDA5)),
                ],
              ),
              const SizedBox(height: 25),
              Text(
                _productName(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _getTagline(),
                style: const TextStyle(
                  color: Color(0xFFD1D9F5),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 25),
              _productIllustration(),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (sections.isEmpty)
          _buildVisualSection('AI INVENTION DETAILS', _aiResponse!)
        else
          ...otherSections.map(
            (section) => _buildVisualSection(
              section['heading']!,
              section['content']!,
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _saveInvention,
            icon: const Icon(Icons.bookmark_add_rounded),
            label: const Text('Save This Invention'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: blue),
              padding: const EdgeInsets.all(17),
            ),
          ),
        ),
      ],
    );
  }

  Widget _productIllustration() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF101A35),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Icon(Icons.view_in_ar_rounded, color: blue),
                SizedBox(width: 9),
                Text(
                  'AI GENERATED PROTOTYPE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_aiImageBase64 != null)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                  maxHeight: 300,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.memory(
                    base64Decode(_aiImageBase64!),
                    width: 420,
                    height: 300,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Padding(
                        padding: EdgeInsets.all(25),
                        child: Text(
                          'Unable to display prototype image.',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          else if (_isImageLoading)
            const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: blue),
                    SizedBox(height: 15),
                    Text(
                      'Designing your prototype...',
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'AI is creating your product visualization.',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            )
          else if (_aiImageError != null)
            Padding(
              padding: const EdgeInsets.all(18),
              child: SelectableText(
                'Image generation failed:\n$_aiImageError',
                style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 12,
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Icon(
                  Icons.precision_manufacturing_rounded,
                  color: Color(0xFF9CB2FF),
                  size: 65,
                ),
              ),
            ),
          const SizedBox(height: 10),
          const Text(
            'AI-generated concept visualization • Not a physical prototype',
            style: TextStyle(color: muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualSection(String heading, String content) {
    final title = heading
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .toUpperCase();

    IconData icon = Icons.auto_awesome_rounded;
    Color color = blue;

    if (title.contains('PROBLEM')) {
      icon = Icons.track_changes_rounded;
      color = const Color(0xFFFFBD65);
    } else if (title.contains('CONCEPT')) {
      icon = Icons.lightbulb_rounded;
      color = const Color(0xFFFFD166);
    } else if (title.contains('WORKS')) {
      icon = Icons.settings_suggest_rounded;
      color = const Color(0xFF55B7F2);
    } else if (title.contains('COMPONENT')) {
      icon = Icons.widgets_rounded;
      color = purple;
    } else if (title.contains('VISUAL')) {
      icon = Icons.view_in_ar_rounded;
      color = const Color(0xFF5BD69A);
    } else if (title.contains('PROTOTYPE')) {
      icon = Icons.build_circle_rounded;
      color = const Color(0xFFFFBD65);
    } else if (title.contains('LIMITATION') || title.contains('CHALLENGE')) {
      icon = Icons.warning_amber_rounded;
      color = const Color(0xFFFF8C83);
    } else if (title.contains('FUTURE')) {
      icon = Icons.rocket_launch_rounded;
      color = const Color(0xFF5BD69A);
    }

    final isSteps =
        title.contains('WORKS') ||
        title.contains('PROTOTYPE') ||
        title.contains('COMPONENT');

    final lines = content
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(19),
      decoration: _decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          if (title.contains('VISUAL'))
            _visualDescription(content)
          else if (isSteps)
            _numberedContent(lines, color)
          else
            SelectableText(
              content.trim(),
              style: const TextStyle(
                color: Color(0xFFDCE5FA),
                fontSize: 13,
                height: 1.8,
              ),
            ),
        ],
      ),
    );
  }

  Widget _numberedContent(List<String> lines, Color color) {
    return Column(
      children: List.generate(lines.length, (index) {
        final text = lines[index]
            .replaceFirst(RegExp(r'^[-*•]\s*'), '')
            .replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '')
            .trim();

        if (text.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 29,
                height: 29,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFFDCE5FA),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _visualDescription(String content) {
    return SelectableText(
      content,
      style: const TextStyle(
        color: Color(0xFFDCE5FA),
        fontSize: 13,
        height: 1.7,
      ),
    );
  }

  Widget _loadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: _decoration(),
      child: const Column(
        children: [
          CircularProgressIndicator(color: blue),
          SizedBox(height: 20),
          Text(
            'Dreaming up something extraordinary...',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your AI inventor is working on a solution.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF401D2A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
      ),
      child: SelectableText(
        'Something went wrong:\n$error',
        style: const TextStyle(color: Colors.white, fontSize: 13),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: _decoration(),
      child: const Column(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: Color(0xFFFFD166),
            size: 45,
          ),
          SizedBox(height: 12),
          Text(
            'Your next big idea starts here.',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Enter a problem above and let INVENTORA AI create a blueprint.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedInventions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Your Saved Ideas', '📚'),
          const SizedBox(height: 8),
          const Text(
            'Keep your favourite invention concepts together.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 22),
          if (savedInventions.isEmpty)
            _emptyState()
          else
            ...savedInventions.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: _decoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb,
                          color: Color(0xFFFFD166),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item['title']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() => savedInventions.remove(item));
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      item['problem']!,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    if (item['image']!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            base64Decode(item['image']!),
                            width: 180,
                            height: 140,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      item['response']!,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFDCE5FA),
                        height: 1.5,
                        fontSize: 12,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _aiResponse = item['response'];
                          _chatController.text = item['problem']!;
                          _aiImageBase64 = item['image']!.isEmpty
                              ? null
                              : item['image'];
                          _aiImageError = null;
                          _aiError = null;
                          _isImageLoading = false;
                          selectedIndex = 1;
                        });
                      },
                      child: const Text('Open invention'),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildExploreIdeas() {
    final ideas = [
      {
        'title': 'Smart Water Saver',
        'description': 'Reduce water wastage in everyday life.',
        'icon': Icons.water_drop_rounded,
        'color': const Color(0xFF55B7F2),
        'prompt': 'Create an invention to reduce water wastage at home.',
      },
      {
        'title': 'Hostel Innovation',
        'description': 'Make hostel life easier and smarter.',
        'icon': Icons.hotel_rounded,
        'color': const Color(0xFFB18AFF),
        'prompt': 'Create a useful invention for hostel students.',
      },
      {
        'title': 'Green Future',
        'description': 'Invent something to help the environment.',
        'icon': Icons.eco_rounded,
        'color': const Color(0xFF5BD69A),
        'prompt': 'Create an invention to reduce plastic pollution.',
      },
      {
        'title': 'Smart Home',
        'description': 'Solve common problems around the house.',
        'icon': Icons.home_rounded,
        'color': const Color(0xFFFFC36C),
        'prompt': 'Create a smart home invention that saves electricity.',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Explore Possibilities', '🌎'),
          const SizedBox(height: 9),
          const Text(
            'Pick a field and start imagining new solutions.',
            style: TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 22),
          ...ideas.map(
            (idea) => _problemCard(
              idea['title'] as String,
              idea['description'] as String,
              idea['icon'] as IconData,
              idea['color'] as Color,
              idea['prompt'] as String,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Settings', '⚙️'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _decoration(),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFF293A70),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INVENTORA AI User',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Innovation Workspace',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _settingTile(Icons.palette_rounded, 'Appearance', 'Dark theme'),
          _settingTile(Icons.auto_awesome, 'AI Assistant', 'Gemini powered'),
          _settingTile(Icons.info_outline, 'About', 'INVENTORA AI'),
          if (widget.onSignOut != null)
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.white),
              ),
              onTap: widget.onSignOut,
            ),
        ],
      ),
    );
  }

  Widget _settingTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _decoration(),
      child: ListTile(
        leading: Icon(icon, color: blue),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        trailing: const Icon(Icons.chevron_right, color: muted),
      ),
    );
  }

  Widget _sectionTitle(String title, String emoji) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _problemCard(
    String title,
    String description,
    IconData icon,
    Color color,
    String prompt,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openGenerator(prompt),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: _decoration(),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.13),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 25),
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
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: muted,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _decoration() {
    return BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFF25324B)),
    );
  }
}
