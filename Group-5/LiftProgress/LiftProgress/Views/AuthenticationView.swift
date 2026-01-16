import SwiftUI

struct AuthenticationView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var name = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 10) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text(isLoginMode ? "Welcome Back" : "Create Account")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(isLoginMode ? "Sign in to your account" : "Join SetList today")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                // Form
                VStack(spacing: 20) {
                    if !isLoginMode {
                        TextField("Full Name", text: $name)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.words)
                    }
                    
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !isLoginMode {
                        SecureField("Confirm Password", text: $confirmPassword)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                .padding(.horizontal, 30)
                
                // Action Button
                Button(action: handleAuthentication) {
                    Text(isLoginMode ? "Sign In" : "Create Account")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal, 30)
                
                // Toggle between Login/Signup
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isLoginMode.toggle()
                        clearFields()
                    }
                }) {
                    HStack {
                        Text(isLoginMode ? "Don't have an account?" : "Already have an account?")
                            .foregroundColor(.secondary)
                        Text(isLoginMode ? "Sign Up" : "Sign In")
                            .foregroundColor(.blue)
                            .fontWeight(.semibold)
                    }
                }
                .padding(.top, 10)
                
                Spacer()
            }
            .navigationTitle("Authentication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .alert("Authentication", isPresented: $showingAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func handleAuthentication() {
        // Mock authentication - doesn't actually work
        if isLoginMode {
            if email.isEmpty || password.isEmpty {
                alertMessage = "Please fill in all fields"
                showingAlert = true
            } else {
                alertMessage = "Login successful! (This is a mock)"
                showingAlert = true
                // In a real app, you would dismiss the view here
                // presentationMode.wrappedValue.dismiss()
            }
        } else {
            if name.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
                alertMessage = "Please fill in all fields"
                showingAlert = true
            } else if password != confirmPassword {
                alertMessage = "Passwords do not match"
                showingAlert = true
            } else {
                alertMessage = "Account created successfully! (This is a mock)"
                showingAlert = true
                // In a real app, you would dismiss the view here
                // presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    private func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
        name = ""
    }
}

#Preview {
    AuthenticationView()
}
