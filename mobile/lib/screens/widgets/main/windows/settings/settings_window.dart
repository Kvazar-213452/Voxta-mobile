import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'modal.dart';
import 'header.dart';
import 'footer.dart';
import '../../../../../models/storage_settings.dart';
import '../../../../../models/storage_user.dart';
import '../../../../../models/interface/settings.dart';
import '../../../../../app_colors.dart';

class SettingsScreenWidget extends StatefulWidget {
  const SettingsScreenWidget({super.key});

  @override
  State<SettingsScreenWidget> createState() => _SettingsScreenWidgetState();
}

class _SettingsScreenWidgetState extends State<SettingsScreenWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  bool _darkMode = true;
  bool _browserNotifications = false;
  bool _doNotDisturb = false;
  bool _readReceipts = true;
  bool _onlineStatus = true;
  String _selectedLanguage = 'uk';
  String _encryptionLevel = 'medium'; // medium, strong, hyper
  int _pasw = 0;

  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadSettings();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await SettingsDB.getSettings();
      if (settings != null) {
        setState(() {
          _darkMode = settings.darkMode;
          _browserNotifications = settings.browserNotifications;
          _doNotDisturb = settings.doNotDisturb;
          _readReceipts = settings.readReceipts;
          _onlineStatus = settings.onlineStatus;
          _selectedLanguage = settings.language;
          _encryptionLevel = settings.encryptionLevel;
          _pasw = settings.pasw;
          _passwordController.text =
              _pasw == 0 ? '' : _pasw.toString().padLeft(6, '0');
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Помилка завантаження налаштувань: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettingsToDb() async {
    try {
      final settings = Settings(
        darkMode: _darkMode,
        browserNotifications: _browserNotifications,
        doNotDisturb: _doNotDisturb,
        language: _selectedLanguage,
        readReceipts: _readReceipts,
        onlineStatus: _onlineStatus,
        encryptionLevel: _encryptionLevel,
        pasw: _pasw,
      );

      await SettingsDB.saveSettings(settings);
    } catch (e) {
      print('Помилка збереження налаштувань: $e');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _closeSettings() {
    _animationController.reverse().then((_) {
      Navigator.of(context).pop();
    });
  }

  void _saveSettings() async {
    _showLoadingDialog();

    try {
      await _saveSettingsToDb();
      Navigator.of(context).pop();
      _showSuccessModal();
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorDialog();
    }
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandGreen),
            ),
          ),
    );
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.gradientMiddle,
            title: Text(
              'Помилка',
              style: TextStyle(color: AppColors.whiteText),
            ),
            content: Text(
              'Не вдалося зберегти налаштування. Спробуйте ще раз.',
              style: TextStyle(color: AppColors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'OK',
                  style: TextStyle(color: AppColors.brandGreen),
                ),
              ),
            ],
          ),
    );
  }

  void _showSuccessModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const SuccessModalWidget(),
    ).then((_) {
      _closeSettings();
    });
  }

  void _resetSettings() {
    setState(() {
      _darkMode = true;
      _browserNotifications = false;
      _doNotDisturb = false;
      _readReceipts = true;
      _onlineStatus = true;
      _selectedLanguage = 'uk';
      _encryptionLevel = 'medium';
      _pasw = 0;
      _passwordController.clear();
    });
  }

  void _resetPassword() {
    setState(() {
      _pasw = 0;
      _passwordController.clear();
    });
  }

  void _onPasswordChanged(String value) {
    if (value.length == 6) {
      final intValue = int.tryParse(value);
      if (intValue != null) {
        setState(() {
          _pasw = intValue;
        });
      }
    } else {
      setState(() {
        _pasw = 0;
      });
    }
  }

  void _logout() {
    deleteJWTStorage();
    Navigator.of(context).pop();
  }

  String _getEncryptionLevelLabel(String level) {
    switch (level) {
      case 'medium':
        return 'Середнє';
      case 'strong':
        return 'Сильне';
      case 'hyper':
        return 'Гіпер сильне РОЗРОБЛЯЄТЬСЯ';
      default:
        return 'Середнє';
    }
  }

  String _getEncryptionLevelDescription(String level) {
    switch (level) {
      case 'medium':
        return 'Базове шифрування для повсякденного використання';
      case 'strong':
        return 'Посилене шифрування для важливих даних';
      case 'hyper':
        return 'Максимальний рівень захисту';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: AppColors.profileBackground,
          body: Transform.translate(
            offset: Offset(
              MediaQuery.of(context).size.width * _slideAnimation.value,
              0,
            ),
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: SafeArea(
                child:
                    _isLoading
                        ? Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.brandGreen,
                            ),
                          ),
                        )
                        : Column(
                          children: [
                            SettingsHeaderWidget(onBackPressed: _closeSettings),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 20),
                                    _buildAppearanceSection(),
                                    _buildSecuritySection(),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            ),
                            SettingsFooterWidget(
                              onLogout: _logout,
                              onReset: _resetSettings,
                              onSave: _saveSettings,
                            ),
                          ],
                        ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppearanceSection() {
    return _buildSection(
      title: '🎨 Зовнішній вигляд',
      children: [
        _buildToggleItem(
          title: 'Темна тема',
          subtitle: 'Використовувати темну тему оформлення',
          value: _darkMode,
          onChanged: (value) => setState(() => _darkMode = value),
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return _buildSection(
      title: '🔒 Безпека',
      children: [
        _buildEncryptionLevelItem(),
        _buildPasswordInputItem(),
      ],
    );
  }

  Widget _buildEncryptionLevelItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteTransparent05,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.whiteTransparent10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Рівень шифрування',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.whiteText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Оберіть рівень захисту ваших повідомлень',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.whiteTransparent60,
            ),
          ),
          const SizedBox(height: 15),
          _buildEncryptionOption('medium', '🔒'),
          const SizedBox(height: 8),
          _buildEncryptionOption('strong', '🔐'),
          const SizedBox(height: 8),
          _buildEncryptionOption('hyper', '🛡️'),
        ],
      ),
    );
  }

  Widget _buildEncryptionOption(String level, String icon) {
    final isSelected = _encryptionLevel == level;
    
    return GestureDetector(
      onTap: () => setState(() => _encryptionLevel = level),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandGreen.withOpacity(0.2)
              : AppColors.whiteTransparent10,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.brandGreen
                : AppColors.whiteTransparent20,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getEncryptionLevelLabel(level),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.brandGreen
                          : AppColors.whiteText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getEncryptionLevelDescription(level),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.whiteTransparent60,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.brandGreen,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordInputItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteTransparent05,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.whiteTransparent10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Пароль додатка',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.whiteText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Встановити 6-цифровий пароль для входу',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.whiteTransparent60,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _resetPassword,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 30),
                ),
                child: Text(
                  'Вимкнути',
                  style: TextStyle(color: AppColors.errorRed, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.whiteTransparent10,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.whiteTransparent20),
            ),
            child: TextField(
              controller: _passwordController,
              keyboardType: TextInputType.number,
              obscureText: false,
              maxLength: 6,
              onChanged: _onPasswordChanged,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 16,
                letterSpacing: 8,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0 0 0 0 0 0',
                hintStyle: TextStyle(
                  color: AppColors.whiteTransparent30,
                  fontSize: 16,
                  letterSpacing: 8,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                counterText: '',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.whiteText,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteTransparent05,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.whiteTransparent10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.whiteText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.whiteTransparent60,
                  ),
                ),
              ],
            ),
          ),
          _buildToggleSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 26,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: value ? AppColors.brandGreen : AppColors.whiteTransparent20,
          border: Border.all(color: AppColors.whiteTransparent10),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.whiteText,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}