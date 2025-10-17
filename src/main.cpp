#include <iostream>
#include <string>
#include <vector>
#include <memory>
#include <thread>
#include <chrono>

// Simple C++11 features to demonstrate compatibility
class GreetingService {
private:
    std::string message;
    std::vector<std::string> history;

public:
    GreetingService(const std::string& msg) : message(msg) {}

    void greet(const std::string& name) {
        auto fullGreeting = message + ", " + name + "!";
        std::cout << fullGreeting << std::endl;
        history.push_back(fullGreeting);
    }

    void showHistory() const {
        std::cout << "\nGreeting history:" << std::endl;
        for (const auto& entry : history) {
            std::cout << "  - " << entry << std::endl;
        }
    }
};

int main() {
    std::cout << "=== C++11 RHEL Compatibility Test ===" << std::endl;

    // Display build information
    std::cout << "\nBuild Information:" << std::endl;
    std::cout << "  C++ Standard: " << __cplusplus << std::endl;
    #ifdef __GLIBC__
    std::cout << "  glibc version: " << __GLIBC__ << "." << __GLIBC_MINOR__ << std::endl;
    #endif
    #ifdef __clang__
    std::cout << "  Compiler: Clang " << __clang_major__ << "." << __clang_minor__ << std::endl;
    #elif defined(__GNUC__)
    std::cout << "  Compiler: GCC " << __GNUC__ << "." << __GNUC_MINOR__ << std::endl;
    #endif

    // Use C++11 features
    auto service = std::make_shared<GreetingService>("Hello");

    service->greet("RHEL 7");
    service->greet("RHEL 9");

    // Lambda function (C++11)
    auto delayedGreeting = [&service]() {
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
        service->greet("Developer");
    };

    delayedGreeting();
    service->showHistory();

    std::cout << "\n=== Test completed successfully! ===" << std::endl;

    return 0;
}
