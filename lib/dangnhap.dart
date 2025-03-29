import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.0),
            color: Colors.green,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Quản Lý Chi Tiêu",
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Đăng nhập",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.person),
                      labelText: "Tên tài khoản",
                      border: OutlineInputBorder(),
                    ),
                    // The title of the screen is displayed in a bold font.
                  ),
                  SizedBox(height: 10),
                  TextField(
                    obscureText: true,
                    // A small gap is added between the title and the form.
                    decoration: InputDecoration(
                      // The username field is a text field with a label.
                      prefixIcon: Icon(Icons.lock),
                      labelText: "Mật khẩu",
                      // A prefix icon is displayed at the beginning of the field.
                      border: OutlineInputBorder(),
                    ),
                    // The border is an outline border.
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    // A small gap is added between the fields.
                    onPressed: () {},
                    // The password field is a text field with a label.
                    style: ElevatedButton.styleFrom(
                      // The text is obscured so that it is not visible to the user.
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        // A prefix icon is displayed at the beginning of the field.
                        horizontal: 100,
                        vertical: 15,
                        // The border is an outline border.
                      ),
                    ),
                    child: Text(
                      // A small gap is added between the fields and the button.
                      "Đăng Nhập",
                      style: TextStyle(color: Colors.white),
                      // The button is an elevated button with a green background.
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    // The button has some padding around it.
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Chưa có tài khoản? "),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          "Đăng Ký",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            // A small gap is added between the button and the text.
                          ),
                          // The text is centered horizontally.
                        ),
                      ),
                    ],
                    // The text is displayed with a default font.
                  ),
                  // The link is displayed with a bold font.
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
