# Juntar o vídeo final

O vídeo final (489 MB) foi dividido em partes de 95 MB para caber no GitHub.
Para juntar (Linux/macOS/Git Bash):

    cat goodnight_moon_v3_final.mp4.part* > goodnight_moon_v3_final.mp4

Windows (PowerShell):

    Get-Content goodnight_moon_v3_final.mp4.part* -Encoding Byte -ReadCount 0 | Set-Content goodnight_moon_v3_final.mp4 -Encoding Byte

Verificação: o arquivo final tem 489326550 bytes e 1080x1920, 170,8 s.
