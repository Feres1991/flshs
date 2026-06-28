class Teacher {
  final int id;
  final String name;
  final String? email;
  final String? mobile;
  final String? image;
  final String? designation;
  final String? experience;
  final String? department;
  final String? education;
  final String? address;

  Teacher({
    required this.id,
    required this.name,
    this.email,
    this.mobile,
    this.image,
    this.designation,
    this.experience,
    this.department,
    this.education,
    this.address,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) => Teacher(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        mobile: json['mobile'],
        image: json['image'],
        designation: json['designation'],
        experience: json['experience'],
        department: json['department'],
        education: json['qualification'],
        address: json['present_address'],
      );
}
