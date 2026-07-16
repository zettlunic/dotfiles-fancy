# Profile-specific shell settings.
export DOTFILES_PROFILE="work"

# Trust the corporate proxy's root CAs (exported from the macOS System keychain).
# Regenerate with: dotfiles-work/bin/export-proxy-ca
export NODE_EXTRA_CA_CERTS="$HOME/.config/certs/proxy-ca.pem"
# export SSL_CERT_FILE="$HOME/.config/certs/proxy-ca.pem"

# Uncomment if work tooling requires a fixed Homebrew OpenJDK.
# export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
# export PATH="$JAVA_HOME/bin:$PATH"

# Android Studio is installed through JetBrains Toolbox; the SDK lives here by default.
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
