import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/chat_controller.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:wanderlink/views/screens/friends/inbox.dart';

class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  final ChatController chatController = Get.find<ChatController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chatController.getAllThreads();
    });
  }

  Future<void> _refresh() async {
    await chatController.getAllThreads();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isScrollable: false,
      tabIndex: 2,
      title: "Messages",
      // We keep your "children" contract, but ensure the list fills remaining height.
      children: [
        Expanded(
          child: Obx(() {
            final list = chatController.threads;

            if (chatController.isLoading.value && list.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (list.isEmpty) {
              // Keep RefreshIndicator functional with an always-scrollable list.
              return RefreshIndicator(
                onRefresh: _refresh,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: ListView(
                    padding: EdgeInsets.zero,
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 160),
                      Center(child: Text("No conversations yet.")),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ListView.separated(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    indent: 72, // align under text (after avatar)
                    endIndent: 16,
                    color: Color(0xFFE7ECF3),
                  ),
                  itemBuilder: (context, index) {
                    final thread = list[index];
                    final other = thread.otherUser;

                    final username =
                    (other.username?.toString().trim().isNotEmpty ?? false)
                        ? other.username
                        : "Unknown";
                    final profilePic = (other.profilePic ?? "").toString();
                    final lastMsg = thread.lastMessage;
                    final isPhoto = (lastMsg?.messageType == "image");
                    final sent = lastMsg?.isMe ?? false;

                    // 🔹 Unread count (get it from your model if present)
                    final int unread =
                    (thread.unreadCount is int) ? thread.unreadCount : 0;

                    final String time =
                    _formatTime(thread.updatedAt ?? DateTime.now());

                    return GestureDetector(
                      onTap: () async {
                        int threadId = int.tryParse('${thread.id}') ?? 0;
                        await chatController.openThread(threadId);
                        Get.to(() =>
                            Inbox(threadId: threadId, username: username))
                            ?.then((_) => chatController.getAllThreads());
                      },
                      child: Container(
                        // Light blue background when unread > 0 (like your screenshot’s highlighted tile)
                        color: unread > 0
                            ? const Color(0xFFEAF3FF)
                            : Colors.white.withAlpha((80 * 2.55).toInt()),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: _messageTile(
                          username: username,
                          profilePic: profilePic,
                          lastMessage: lastMsg?.msgText ?? "",
                          time: time,
                          unreadCount: unread,
                          sent: sent,
                          isPhoto: isPhoto,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  /// =======================
  /// Message Tile UI (unchanged signature)
  /// =======================
  Widget _messageTile({
    required String username,
    required String profilePic,
    required String lastMessage,
    required String time,
    int unreadCount = 0,
    bool sent = false,
    bool isPhoto = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Avatar
        ProfilePicture(
          image: profilePic.isNotEmpty
              ? profilePic
              : "https://thispersondoesnotexist.com",
          size: 48,
          borderWidth: 0,
        ),
        const SizedBox(width: 12),

        // Name + last line
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // First row: Name + Time
              Row(
                children: [
                  Expanded(
                    child: Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Color(0xff1B1A57),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF7C8AA6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Second row: ticks/photo icon + preview text
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (sent) ...[
                    const CustomSvg(asset: "assets/icons/sent.svg"),
                    const SizedBox(width: 6),
                  ],
                  if (isPhoto) ...[
                    const CustomSvg(asset: "assets/icons/camera_small.svg"),
                    const SizedBox(width: 6),
                  ],
                  // Message preview
                  Expanded(
                    child: Text(
                      isPhoto ? "Photo" : lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 13,
                        color: Color(0xff4F5E7B),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        // Right-side: Unread badge OR chevron
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (unreadCount > 0)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: const BoxDecoration(
                  color: Color(0xFF2E87FF),
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const SizedBox(
                width: 20,
                height: 20,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: CustomSvg(asset: "assets/icons/arrow_forward.svg"),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Same as yours; shows HH:mm for today, or dd/MM otherwise
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day &&
        time.month == now.month &&
        time.year == now.year) {
      return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    }
    return "${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}";
  }
}
