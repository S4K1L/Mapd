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
  final ChatController chatController = Get.find<ChatController>(); // singleton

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
      children: [
        Expanded( // 👈 give the list a bounded height
          child: Obx(() {
            final list = chatController.threads;

            if (chatController.isLoading.value && list.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (list.isEmpty) {
              // still a scrollable child so RefreshIndicator can attach
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 160),
                    Center(child: Text("No conversations yet.")),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final thread = list[index];
                  final other = thread.otherUser;

                  final username = other.username.isNotEmpty ? other.username : "Unknown";
                  final profilePic = other.profilePic;
                  final lastMsg = thread.lastMessage;
                  final isPhoto = lastMsg?.messageType == "image";
                  final sent = lastMsg?.isMe ?? false;

                  return GestureDetector(
                    onTap: () async {
                      int threadId = int.parse(thread.id);
                      await chatController.openThread(threadId);
                      Get.to(() => Inbox(threadId: threadId, username: username))
                          ?.then((_) => chatController.getAllThreads()); // refresh on return
                    },
                    child: Container(
                      height: 72,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha((80 * 2.55).toInt()),
                      ),
                      child: _messageTile(
                        username: username,
                        profilePic: profilePic,
                        lastMessage: lastMsg?.msgText ?? "",
                        time: _formatTime(thread.updatedAt ?? DateTime.now()),
                        sent: sent,
                        isPhoto: isPhoto,

                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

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
      children: [
        ProfilePicture(
          image: profilePic.isNotEmpty ? profilePic : "https://thispersondoesnotexist.com",
          size: 48,
          borderWidth: 0,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Color(0xff1B1A57),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  if (sent) const CustomSvg(asset: "assets/icons/sent.svg"),
                  if (isPhoto) const CustomSvg(asset: "assets/icons/camera_small.svg"),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      isPhoto ? "Photo" : lastMessage,
                      style: const TextStyle(
                        fontWeight: FontWeight.w300,
                        fontSize: 11,
                        color: Color(0xff4F5E7B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(time, style: const TextStyle(fontSize: 12, color: Color(0xff333333))),
          ],
        ),
        const SizedBox(
          width: 16,
          child: Align(
            alignment: Alignment.centerRight,
            child: CustomSvg(asset: "assets/icons/arrow_forward.svg"),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day && time.month == now.month && time.year == now.year) {
      return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
    }
    return "${time.day}/${time.month}";
  }
}

