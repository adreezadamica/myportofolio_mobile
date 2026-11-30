import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail;
    final endedAt = experience.endedAt;

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (thumbnail != null && thumbnail.isNotEmpty) ...[
              Image.network(
                thumbnail,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Category: ${experience.categoryDisplay}'),
            const SizedBox(height: 8),
            Text(experience.isOngoing ? 'Status: Ongoing' : 'Status: Finished'),
            const SizedBox(height: 8),
            Text('Started: ${experience.startedAt ?? '-'}'),
            const SizedBox(height: 8),
            Text(
              'Ended: ${endedAt != null && endedAt.isNotEmpty ? endedAt : '-'}',
            ),
            const SizedBox(height: 8),
            Text('Stars: ${experience.starCount}'),
            if (experience.starredByNames.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Starred by: ${experience.starredByNames}'),
            ],
            const SizedBox(height: 16),
            Text(experience.description),
          ],
        ),
      ),
    );
  }
}
