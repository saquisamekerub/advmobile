import 'package:flutter/material.dart';
import 'comments_page.dart';
import 'post_data.dart';
import 'dart:io';
import 'dart:typed_data'; // Add this import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'v2 PET',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.message_outlined, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          for (var post in posts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Post Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: post['imageBytes'] != null
                              ? MemoryImage(post['imageBytes'])
                              : post['imagePath'] != null
                                  ? (post['imagePath']
                                          .toString()
                                          .startsWith('assets/')
                                      ? AssetImage(post['imagePath'])
                                      : FileImage(File(post['imagePath'])))
                                  : null,
                          child: post['imageBytes'] == null &&
                                  post['imagePath'] == null
                              ? Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          post['username'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  // Post Image
                  post['imageBytes'] != null
                      ? Image.memory(
                          post['imageBytes'],
                          width: double.infinity,
                          height: 300,
                          fit: BoxFit.cover,
                        )
                      : post['imagePath'] != null
                          ? (post['imagePath'].toString().startsWith('assets/')
                              ? Image.asset(
                                  post['imagePath'],
                                  width: double.infinity,
                                  height: 300,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(post['imagePath']),
                                  width: double.infinity,
                                  height: 300,
                                  fit: BoxFit.cover,
                                ))
                          : Container(
                              width: double.infinity,
                              height: 300,
                              color: Colors.grey[300],
                              child: const Center(child: Text("No image")),
                            ),
                  // Post Actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.favorite_border),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.comment_outlined),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CommentsPage(comments: []),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.send_outlined),
                          onPressed: () {},
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.bookmark_border),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  // Post Likes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text(
                      post['likesText'] ?? 'Liked by miguel_harichi and others',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Post Caption
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10.0, vertical: 5.0),
                    child: Text(
                      post['caption'] ?? '',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  // Post Comments Toggle
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CommentsPage(comments: []),
                          ),
                        );
                      },
                      child: Text(
                        post['commentsText'] ?? 'View all comments',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
