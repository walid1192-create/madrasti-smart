
  Widget _section(String heading, List<Lesson> lessons) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...lessons.map((l) {
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(l.language == 'ar' ? 'أ' : 'A'),
              ),
              title: Text(
                l.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(l.subtitle),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonPage(
                      lesson: l,
                      onSpeak: speak,
                      onStar: () => setState(() => stars++),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
