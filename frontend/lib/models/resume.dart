class Resume {
  final String id;
  final Map<String, dynamic> extractedData;

  Resume({required this.id, required this.extractedData});

  factory Resume.fromJson(Map<String, dynamic> json) {
    return Resume(
      id: json['resumeId'],
      extractedData: json['extractedData'],
    );
  }
}
