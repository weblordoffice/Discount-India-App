// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'compare_controller.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final TextEditingController _msgController = TextEditingController();

  CompareController get _controller => Get.isRegistered<CompareController>()
      ? Get.find<CompareController>()
      : Get.put(CompareController());

  final List<String> _quickPrompts = const [
    'Best deals nearby?',
    'Compare prices for me',
    'Recommend products',
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _msgController.clear();
    await _controller.askAssistant(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.w(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'AI Shopping Assistant',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(20.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          // 2. Main Area (Welcome Mascot + Prompts OR Chat Messages)
          Expanded(
            child: Obx(
              () => _controller.messages.isEmpty
                  ? _buildWelcomeView()
                  : _buildChatList(),
            ),
          ),

          // 3. Bottom Rounded Input Bar
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(18),
              8,
              Responsive.w(18),
              Responsive.h(18),
            ),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Container(
                  height: Responsive.h(56),
                  padding: const EdgeInsets.only(left: 18, right: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: const Color(0xFFD5DEE7)),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          onSubmitted: _sendMessage,
                          decoration: InputDecoration(
                            hintText: 'Ask anything...',
                            hintStyle: TextStyle(
                              color: const Color(0xFF8C9AA8),
                              fontSize: Responsive.sp(15.5),
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 46,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => _sendMessage(_msgController.text),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeView() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.w(24),
        vertical: Responsive.h(18),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              SizedBox(height: Responsive.h(12)),

              // AI Robot Mascot Avatar
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: Responsive.w(118),
                    height: Responsive.w(118),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1E88E5).withValues(alpha: 0.28),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.smart_toy_rounded,
                      color: Colors.white,
                      size: Responsive.w(62),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9800),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6),
                        ],
                      ),
                      child: const Icon(
                        Icons.shopping_bag_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: Responsive.h(22)),

              // Soft Blue Greeting Speech Pill
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.w(24),
                  vertical: Responsive.h(14),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FC),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'How can I help you today?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Responsive.sp(17),
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ),

              SizedBox(height: Responsive.h(22)),

              // 3 Suggestion Pill Buttons
              ..._quickPrompts.map(
                (prompt) => Padding(
                  padding: EdgeInsets.only(bottom: Responsive.h(14)),
                  child: SizedBox(
                    width: double.infinity,
                    height: Responsive.h(52),
                    child: ElevatedButton(
                      onPressed: () => _sendMessage(prompt),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _navy,
                        elevation: 3,
                        shadowColor: _navy.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Text(
                        prompt,
                        style: TextStyle(
                          fontSize: Responsive.sp(15.5),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatList() {
    return Obx(
      () => ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.w(18),
          vertical: Responsive.h(12),
        ),
        itemCount: _controller.messages.length,
        itemBuilder: (context, index) {
          final msg = _controller.messages[index];
        final isUser = msg['isUser'] as bool;
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            decoration: BoxDecoration(
              color: isUser ? _primaryRed : Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _navy.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              msg['text'] as String,
              style: TextStyle(
                color: isUser ? Colors.white : _navy,
                fontSize: Responsive.sp(14.5),
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        );
      },
      ),
    );
  }
}
