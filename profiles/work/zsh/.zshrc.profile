# Profile-specific shell settings.
export DOTFILES_PROFILE="work"

# Enable these only if your work environment requires custom certificates.
# export NODE_EXTRA_CA_CERTS="$HOME/.config/certs/ca-bundle.pem"
# export SSL_CERT_FILE="$HOME/.config/certs/ca-bundle.pem"

# Uncomment if work tooling requires a fixed Homebrew OpenJDK.
# export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
# export PATH="$JAVA_HOME/bin:$PATH"

# Android Studio is installed through JetBrains Toolbox; the SDK lives here by default.
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
