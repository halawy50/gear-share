import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('السياسة والخصوصية'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'سياسة الخصوصية',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 16),
                Text(
                  'نحن نهتم بخصوصيتك ونلتزم بحماية معلوماتك الشخصية. '
                      'من خلال استخدامك لهذا التطبيق، فإنك توافق على سياسة الخصوصية هذه.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 16),
                Text(
                  '1. جمع المعلومات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'قد نقوم بجمع بعض المعلومات الشخصية مثل الاسم والبريد الإلكتروني وبيانات الاستخدام لتحسين خدماتنا.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 16),
                Text(
                  '2. استخدام المعلومات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'نستخدم المعلومات لتحسين تجربة المستخدم، وتقديم الدعم، والتواصل معك بشأن تحديثات التطبيق.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 16),
                Text(
                  '3. مشاركة المعلومات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'نحن لا نشارك معلوماتك الشخصية مع أطراف ثالثة إلا في الحالات التي تتطلبها القوانين أو لحماية حقوقنا.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 16),
                Text(
                  '4. التغييرات على السياسة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'قد نقوم بتحديث هذه السياسة من وقت لآخر، وسيتم إشعارك بأي تغييرات من خلال التطبيق أو البريد الإلكتروني.',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 24),
                Text(
                  'إذا كان لديك أي استفسارات، لا تتردد في التواصل معنا.\n0 102 137 0105',
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
