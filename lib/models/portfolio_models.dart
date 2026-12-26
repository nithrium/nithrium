class ProfileSettings {
  final String id;
  final String fullName;
  final String handle;
  final String headline;
  final String subheadline;
  final String aboutText;
  final String location;
  final String email;
  final String websiteUrl;
  final String githubUrl;
  final String linkedinUrl;
  final String resumeUrl;
  final String avatarUrl;
  final bool availableForWork;

  const ProfileSettings({
    required this.id,
    required this.fullName,
    required this.handle,
    required this.headline,
    required this.subheadline,
    required this.aboutText,
    required this.location,
    required this.email,
    required this.websiteUrl,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.resumeUrl,
    required this.avatarUrl,
    required this.availableForWork,
  });

  factory ProfileSettings.fallback() => const ProfileSettings(
        id: 'default',
        fullName: 'Nitin Mahadev',
        handle: 'nithrium',
        headline: 'Ethical Hacker & Full Stack Developer',
        subheadline:
            'Crafting AI-powered mobile applications, intelligent agriculture & water-tech systems, and security-first full-stack software.',
        aboutText:
            'Computer Science & Engineering student at Vidyavardhaka College of Engineering (VVCE), Mysuru. I build cross-platform Flutter apps, AI/ML solutions like WeedGuard AI and Hydro IQ, Python automation agents, and cybersecurity tools.',
        location: 'Mysuru, India',
        email: 'nithrium.me@protonmail.com',
        websiteUrl: 'https://nithrium.duckdns.org',
        githubUrl: 'https://github.com/nithrium',
        linkedinUrl: 'https://www.linkedin.com/in/nitin-mahadev-545455448',
        resumeUrl: '',
        avatarUrl: 'https://avatars.githubusercontent.com/u/250771780?v=4',
        availableForWork: true,
      );

  factory ProfileSettings.fromJson(Map<String, dynamic> json) {
    return ProfileSettings(
      id: (json['id'] ?? 'default').toString(),
      fullName: (json['full_name'] ?? 'Nitin Mahadev').toString(),
      handle: (json['handle'] ?? 'nithrium').toString(),
      headline:
          (json['headline'] ?? 'Ethical Hacker & Full Stack Developer').toString(),
      subheadline: (json['subheadline'] ?? '').toString(),
      aboutText: (json['about_text'] ?? '').toString(),
      location: (json['location'] ?? 'Mysuru, India').toString(),
      email: (json['email'] ?? 'nithrium.me@protonmail.com').toString(),
      websiteUrl: (json['website_url'] ?? 'https://nithrium.duckdns.org').toString(),
      githubUrl: (json['github_url'] ?? 'https://github.com/nithrium').toString(),
      linkedinUrl: (json['linkedin_url'] ?? '').toString(),
      resumeUrl: (json['resume_url'] ?? '').toString(),
      avatarUrl: (json['avatar_url'] ?? '').toString(),
      availableForWork: json['available_for_work'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'handle': handle,
        'headline': headline,
        'subheadline': subheadline,
        'about_text': aboutText,
        'location': location,
        'email': email,
        'website_url': websiteUrl,
        'github_url': githubUrl,
        'linkedin_url': linkedinUrl,
        'resume_url': resumeUrl,
        'avatar_url': avatarUrl,
        'available_for_work': availableForWork,
      };
}

class ProjectItem {
  final String id;
  final String title;
  final String slug;
  final String tagline;
  final String description;
  final String category;
  final List<String> techStack;
  final String githubUrl;
  final String liveUrl;
  final String imageUrl;
  final List<String> highlights;
  final bool isFlagship;
  final bool isFeatured;
  final int displayOrder;

  const ProjectItem({
    required this.id,
    required this.title,
    required this.slug,
    required this.tagline,
    required this.description,
    required this.category,
    required this.techStack,
    required this.githubUrl,
    required this.liveUrl,
    required this.imageUrl,
    required this.highlights,
    required this.isFlagship,
    required this.isFeatured,
    required this.displayOrder,
  });

  factory ProjectItem.fromJson(Map<String, dynamic> json) {
    return ProjectItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'Flutter').toString(),
      techStack: List<String>.from(json['tech_stack'] ?? const []),
      githubUrl: (json['github_url'] ?? '').toString(),
      liveUrl: (json['live_url'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      highlights: List<String>.from(json['highlights'] ?? const []),
      isFlagship: json['is_flagship'] as bool? ?? false,
      isFeatured: json['is_featured'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'slug': slug,
        'tagline': tagline,
        'description': description,
        'category': category,
        'tech_stack': techStack,
        'github_url': githubUrl,
        'live_url': liveUrl,
        'image_url': imageUrl,
        'highlights': highlights,
        'is_flagship': isFlagship,
        'is_featured': isFeatured,
        'display_order': displayOrder,
      };

  static List<ProjectItem> fallbackList() => const [
        ProjectItem(
          id: '1',
          title: 'WeedGuard AI',
          slug: 'weedguard-ai',
          tagline: 'AI-Powered Precision Weed Identification & Field Management',
          description:
              'Precision agriculture mobile application using computer vision and AI to identify weed species in real time, analyze field health, and recommend targeted weed management strategies that reduce herbicide waste.',
          category: 'AI',
          techStack: ['Flutter', 'Dart', 'Computer Vision', 'AI/ML', 'Mobile'],
          githubUrl: 'https://github.com/nithrium/weedguard-ai',
          liveUrl: '',
          imageUrl: '',
          highlights: [
            'Real-time crop vs. weed classification',
            'Field-level infestation analysis',
            'Targeted treatment recommendations',
          ],
          isFlagship: true,
          isFeatured: true,
          displayOrder: 1,
        ),
        ProjectItem(
          id: '2',
          title: 'Hydro IQ',
          slug: 'hydro-iq',
          tagline: 'Smart Water Intelligence & Conservation Platform',
          description:
              'Intelligent water monitoring, analytics, and conservation platform engineered to track usage patterns, detect anomalies, and optimize water distribution with real-time dashboards and automated alerts.',
          category: 'AI',
          techStack: ['Flutter', 'Cloud DB', 'IoT Analytics', 'Dart', 'AI'],
          githubUrl: 'https://github.com/nithrium',
          liveUrl: '',
          imageUrl: '',
          highlights: [
            'Real-time water quality & usage telemetry',
            'Anomaly & leak alert engine',
            'Actionable conservation insights',
          ],
          isFlagship: true,
          isFeatured: true,
          displayOrder: 2,
        ),
        ProjectItem(
          id: '3',
          title: 'PhishEye',
          slug: 'phisheye',
          tagline: 'Phishing Detection & URL Threat Analysis',
          description:
              'Security-focused Flutter application built to inspect suspicious URLs, detect phishing indicators, and protect users from social engineering attacks.',
          category: 'Cybersecurity',
          techStack: ['Flutter', 'Dart', 'Cybersecurity', 'Threat Intel'],
          githubUrl: 'https://github.com/nithrium/phisheye',
          liveUrl: '',
          imageUrl: '',
          highlights: [
            'URL heuristic inspection',
            'Phishing risk scoring',
          ],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 3,
        ),
        ProjectItem(
          id: '4',
          title: 'DevDebt Agent',
          slug: 'devdebt-agent',
          tagline: 'Autonomous Technical Debt Analyzer',
          description:
              'Python-based AI agent that scans repositories to surface technical debt, code smells, and prioritized refactoring recommendations.',
          category: 'Python',
          techStack: ['Python', 'AI Agents', 'Static Analysis'],
          githubUrl: 'https://github.com/nithrium/devdebt-agent',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Automated codebase scanning', 'Prioritized debt report'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 4,
        ),
        ProjectItem(
          id: '5',
          title: 'HostelHub',
          slug: 'hostelhub',
          tagline: 'Campus Hostel Operations & Student Portal',
          description:
              'Cross-platform Flutter application streamlining hostel room allocation, maintenance requests, notices, and student communication.',
          category: 'Flutter',
          techStack: ['Flutter', 'Dart', 'Full Stack'],
          githubUrl: 'https://github.com/nithrium/hostelhub',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Student & warden workflows', 'Issue tracking'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 5,
        ),
        ProjectItem(
          id: '6',
          title: 'FashionTrend AI',
          slug: 'fashiontrend-ai',
          tagline: 'AI Style & Trend Discovery App',
          description:
              'Flutter application leveraging AI recommendations to surface emerging fashion trends and personalized outfit suggestions.',
          category: 'AI',
          techStack: ['Flutter', 'Dart', 'AI'],
          githubUrl: 'https://github.com/nithrium/fashiontrend-ai',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Personalized trend feed', 'Modern responsive UI'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 6,
        ),
        ProjectItem(
          id: '7',
          title: 'Snake OpenEnv',
          slug: 'snake-openenv',
          tagline: 'OpenEnv Hackathon RL Environment',
          description:
              'Python environment built for the OpenEnv Hackathon enabling reinforcement learning agents to train and benchmark on classic Snake.',
          category: 'Python',
          techStack: ['Python', 'OpenEnv', 'Reinforcement Learning'],
          githubUrl: 'https://github.com/nithrium/snake-openenv',
          liveUrl: '',
          imageUrl: '',
          highlights: ['OpenEnv hackathon project', 'RL agent benchmark'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 7,
        ),
        ProjectItem(
          id: '8',
          title: 'FitZone',
          slug: 'fitzone',
          tagline: 'Full-Stack Fitness & Workout Web Platform',
          description:
              'Server-rendered web application built with Node.js and EJS for workout tracking, fitness plans, and member management.',
          category: 'Web',
          techStack: ['EJS', 'Node.js', 'JavaScript', 'Web'],
          githubUrl: 'https://github.com/nithrium/FitZone',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Dynamic EJS templates', 'Responsive web UI'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 8,
        ),
        ProjectItem(
          id: '9',
          title: 'VVCE Timetable',
          slug: 'vvce-timetable',
          tagline: 'Smart Academic Schedule Companion',
          description:
              'Flutter utility tailored for VVCE students to view daily class schedules, lab sessions, and quick timetable lookups.',
          category: 'Flutter',
          techStack: ['Flutter', 'Dart', 'Productivity'],
          githubUrl: 'https://github.com/nithrium/vvce_timetable',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Fast offline-friendly schedule', 'Built for VVCE'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 9,
        ),
        ProjectItem(
          id: '10',
          title: 'Nexus Graph',
          slug: 'nexus-graph',
          tagline: 'Social Network Friend Suggestion & Graph Traversal Engine',
          description:
              'Interactive social network friend suggestion and graph traversal engine (BFS & DFS) built with Flutter Web, Dart data structures, and PostgreSQL.',
          category: 'Flutter',
          techStack: ['Flutter Web', 'Dart', 'BFS / DFS', 'PostgreSQL'],
          githubUrl: 'https://github.com/nithrium/nexus-graph',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Interactive BFS & DFS traversal', 'PostgreSQL graph persistence'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 10,
        ),
        ProjectItem(
          id: '11',
          title: 'Smart Grain IoT',
          slug: 'smart-grain-iot',
          tagline: 'Smart Grain Storage Telemetry & IoT Monitoring',
          description:
              'TypeScript-powered IoT monitoring and telemetry platform designed for smart grain storage conditions, environmental sensing, and real-time alerts.',
          category: 'Web',
          techStack: ['TypeScript', 'IoT', 'Telemetry', 'Web'],
          githubUrl: 'https://github.com/nithrium/Smart-Grain-IOT',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Real-time sensor telemetry', 'Automated threshold alerts'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 11,
        ),
        ProjectItem(
          id: '12',
          title: 'Bank Transaction Management',
          slug: 'bank-transaction-management',
          tagline: 'Modern Banking & Transaction Ledger System',
          description:
              'Full-stack JavaScript banking transaction management system for tracking account balances, transfers, and structured ledger histories.',
          category: 'Web',
          techStack: ['JavaScript', 'Web', 'FinTech', 'Full Stack'],
          githubUrl: 'https://github.com/nithrium/Bank-Transaction-Management',
          liveUrl: '',
          imageUrl: '',
          highlights: ['Structured transaction ledger', 'Account & transfer workflows'],
          isFlagship: false,
          isFeatured: true,
          displayOrder: 12,
        ),
      ];
}

class EducationItem {
  final String id;
  final String institution;
  final String degree;
  final String fieldOfStudy;
  final String location;
  final String startYear;
  final String endYear;
  final String grade;
  final String description;
  final List<String> highlights;
  final int displayOrder;

  const EducationItem({
    required this.id,
    required this.institution,
    required this.degree,
    required this.fieldOfStudy,
    required this.location,
    required this.startYear,
    required this.endYear,
    required this.grade,
    required this.description,
    required this.highlights,
    required this.displayOrder,
  });

  factory EducationItem.fromJson(Map<String, dynamic> json) {
    return EducationItem(
      id: (json['id'] ?? '').toString(),
      institution: (json['institution'] ?? '').toString(),
      degree: (json['degree'] ?? '').toString(),
      fieldOfStudy: (json['field_of_study'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      startYear: (json['start_year'] ?? '').toString(),
      endYear: (json['end_year'] ?? '').toString(),
      grade: (json['grade'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      highlights: List<String>.from(json['highlights'] ?? const []),
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'institution': institution,
        'degree': degree,
        'field_of_study': fieldOfStudy,
        'location': location,
        'start_year': startYear,
        'end_year': endYear,
        'grade': grade,
        'description': description,
        'highlights': highlights,
        'display_order': displayOrder,
      };

  static List<EducationItem> fallbackList() => const [
        EducationItem(
          id: 'edu-1',
          institution: 'Vidyavardhaka College of Engineering (VVCE)',
          degree: 'Bachelor of Engineering (B.E.)',
          fieldOfStudy: 'Computer Science & Engineering',
          location: 'Mysuru, Karnataka, India',
          startYear: '2025',
          endYear: '2029',
          grade: 'Pursuing',
          description:
              'Focused on systems programming, cybersecurity, full-stack web & mobile engineering, and applied artificial intelligence.',
          highlights: [
            'Active builder of AI & Flutter applications (WeedGuard AI, Hydro IQ, VVCE Timetable)',
            'Focus areas: Cybersecurity, Malware Analysis, Linux, C/C++, Python',
          ],
          displayOrder: 1,
        ),
      ];
}

class SkillItem {
  final String id;
  final String name;
  final String category;
  final int proficiency;
  final int displayOrder;

  const SkillItem({
    required this.id,
    required this.name,
    required this.category,
    required this.proficiency,
    required this.displayOrder,
  });

  factory SkillItem.fromJson(Map<String, dynamic> json) {
    return SkillItem(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'Languages').toString(),
      proficiency: (json['proficiency'] as num?)?.toInt() ?? 85,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  static List<SkillItem> fallbackList() => const [
        SkillItem(id: 's1', name: 'Dart', category: 'Languages', proficiency: 92, displayOrder: 1),
        SkillItem(id: 's2', name: 'Python', category: 'Languages', proficiency: 88, displayOrder: 2),
        SkillItem(id: 's3', name: 'C', category: 'Languages', proficiency: 85, displayOrder: 3),
        SkillItem(id: 's4', name: 'C++', category: 'Languages', proficiency: 80, displayOrder: 4),
        SkillItem(id: 's5', name: 'JavaScript', category: 'Languages', proficiency: 82, displayOrder: 5),
        SkillItem(id: 's6', name: 'Assembly (ASM)', category: 'Languages', proficiency: 70, displayOrder: 6),
        SkillItem(id: 's7', name: 'Flutter (Mobile & Web)', category: 'Frameworks & Cloud', proficiency: 92, displayOrder: 1),
        SkillItem(id: 's8', name: 'PostgreSQL & Cloud DB', category: 'Frameworks & Cloud', proficiency: 86, displayOrder: 2),
        SkillItem(id: 's9', name: 'Node.js / EJS', category: 'Frameworks & Cloud', proficiency: 80, displayOrder: 3),
        SkillItem(id: 's10', name: 'Git & GitHub', category: 'Frameworks & Cloud', proficiency: 90, displayOrder: 4),
        SkillItem(id: 's11', name: 'Ethical Hacking', category: 'Security & Systems', proficiency: 85, displayOrder: 1),
        SkillItem(id: 's12', name: 'Malware Analysis', category: 'Security & Systems', proficiency: 78, displayOrder: 2),
        SkillItem(id: 's13', name: 'Linux', category: 'Security & Systems', proficiency: 88, displayOrder: 3),
        SkillItem(id: 's14', name: 'Computer Vision / AI', category: 'Security & Systems', proficiency: 82, displayOrder: 4),
      ];
}

class ContactMessage {
  final String id;
  final String senderName;
  final String senderEmail;
  final String subject;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const ContactMessage({
    required this.id,
    required this.senderName,
    required this.senderEmail,
    required this.subject,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory ContactMessage.fromJson(Map<String, dynamic> json) {
    return ContactMessage(
      id: (json['id'] ?? '').toString(),
      senderName: (json['sender_name'] ?? '').toString(),
      senderEmail: (json['sender_email'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
