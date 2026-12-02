-- Drag-and-drop installer menu for GoodbyeDPI-Turkey-Cloudflare.
-- The app bundles macos/ under Contents/Resources and only runs those
-- service_install_*.sh / service_remove.sh scripts as administrator.

property methods : {¬
	{"Standart yöntem (önerilen)", "service_install_dnsredir_turkey.sh"}, ¬
	{"SuperOnline Alternatif 1", "service_install_dnsredir_turkey_alternative_superonline.sh"}, ¬
	{"SuperOnline Alternatif 2", "service_install_dnsredir_turkey_alternative2_superonline.sh"}, ¬
	{"SuperOnline Alternatif 3", "service_install_dnsredir_turkey_alternative3_superonline.sh"}, ¬
	{"SuperOnline Alternatif 4", "service_install_dnsredir_turkey_alternative4_superonline.sh"}, ¬
	{"SuperOnline Alternatif 5", "service_install_dnsredir_turkey_alternative5_superonline.sh"}, ¬
	{"SuperOnline Alternatif 6", "service_install_dnsredir_turkey_alternative6_superonline.sh"}, ¬
	{"Kaldır (ayarları geri al)", "service_remove.sh"}}

on run
	set scriptsDir to (POSIX path of (path to me)) & "Contents/Resources/macos/scripts/"
	set labels to {}
	repeat with m in methods
		set end of labels to item 1 of m
	end repeat

	set picked to choose from list labels with title "GoodbyeDPI Turkey (Cloudflare DNS)" with prompt "Bir yöntem seçin. Seçilen yöntem hizmet olarak kurulur ve Mac her açıldığında otomatik başlar. Tüm yöntemler Cloudflare DNS (1.1.1.1) kullanır." & return & return & "Standart yöntem çalışmazsa sırayla SuperOnline alternatiflerini deneyin." default items {item 1 of labels} OK button name "Devam" cancel button name "Çık"
	if picked is false then return
	set picked to item 1 of picked

	repeat with m in methods
		if (item 1 of m) is picked then set scriptName to item 2 of m
	end repeat

	try
		do shell script "/bin/bash " & quoted form of (scriptsDir & scriptName) & " 2>&1" with administrator privileges
	on error errMsg
		display dialog "İşlem tamamlanamadı:" & return & return & errMsg buttons {"Tamam"} default button 1 with icon stop
		return
	end try

	if scriptName is "service_remove.sh" then
		display dialog "GoodbyeDPI kaldırıldı. Proxy ve DNS ayarları eski haline getirildi." buttons {"Tamam"} default button 1
	else
		display dialog picked & " kuruldu ve çalışıyor (DNS: Cloudflare 1.1.1.1)." & return & return & "Başka bir yönteme geçmek için uygulamayı tekrar açıp yeni yöntemi seçmeniz yeterli. Uygulamayı silmeden önce \"Kaldır\" seçeneğini çalıştırın." buttons {"Tamam"} default button 1
	end if
end run
