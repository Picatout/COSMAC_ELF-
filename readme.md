# COSMAC elf+

![logo](docs/logo%20cosmac%20elf+avec%20fond.jpg)

J'ai fabriqué un ordinateur COSMAC elf présenté comme projet dans [Popular electronics en août 1976](https://archive.org/details/popularelectroni10unse_3/mode/2up?q=%22david+lemmel%22). Bien que le microprocesseur CDP1802 n'est plus en fabrication de nos jours, il est possible d'en trouver sur eBay. J'en avais un dans mon inventaire de composant. 

Je met la mot **elf** en minuscule car il s'agit bien d'un nom et non d'un acronyme. 

Le **elf+**  est différent de l'original au niveau de la mémoire. Alors que l'original ne disposait que de 256 octets de RAM sous la forme de 2 mémoires 2101 de 256x4 bits.  Le **elf+** possède une EEPROM de **8KO**  **AT28C64B** programmable en circuit octet par octet ainsi qu'une mémoire RAM de **32KO** **AS6C62256-55**. 

## spécifications

*  CPU **CDP1802ACE**
* mémoire EEPROM **AT28C64B** de 8KO
* mémoire **AS6C62256-55** de 32KO
* fréquence horloge **2MHZ**, testé fonctionnel avec cristal de **4MHZ**

## schématique 

![elf+ cpu](docs/elf+schematic_cpu.png)

![elf+ mémoire](docs/elf+schematic_memory.png)

![elf+ contrôle](docs/elf+_schematic_control.png)

![elf+ carte d'extention](docs/elf+schematic_xboard.png)

![affichage LCD](docs/elf+schematic_lcd_display.png)

![prototype](docs/prototype.png)

## Assembleur utilisé 

Pour l'assemblage des programmes j'utilise [A18](https://github.com/carangil/A18). Mais il y a aussi  l'assembleur [WEB ASM80](https://beta.asm80.com/asm/1802)

## Vidéos 

J'ai créé une liste de lecture de [vidéos](https://www.youtube.com/playlist?list=PLE1bJN-R7BZ8) sur Youtube 

## mise à jour 

### 2026-11-30

Le Moniteur [termite.asm](termite.asm) est intgégré dans l'EEPROM ainsi que le programme [hex_loader.asm](hex_loader.asm).

* Au démarrage si les toggles switches sont à zéro c'est le **moniteur termite** qui s'exécute. L'émulateur de terminal doit-être configuré à 9600 BAUD, 8 BITS, 1 STOP et pas de contrôle de flux.
* Si les toggles switches affichent une valeur différente de zéro c'est le **moniteur xkey** qui s'exécute.
* Le programme [hex_loader](hex_loader.asm) permet de charger en mémoire RAM un fichier au format Intel HEX tel que généré par l'assembleur a18. Ce programme doit-être lancé à partir du moniteur termite avec la commande
```
1E00G
```

# Utilisation de la mémoire
 
 * **0000.00AF**  moniteur [xkey](xkeyMon.asm)
 * **1C00.1D3F**  programme [hex_loader](hex_loader.asm)
 * **1E00.1FFF**  programme [termite](termite.asm)
 * **8000.FFFF**  RAM 
 
### 2026-12-03

Ajout du programme [self_eeprog](self_eeprog.asm) pour permettre la programmation de l'EEPROM sans l'enlever du circuit. La procédure est la suivante.

1. Partir de termite lancé hex_loader. qui est à l'adresse 0x1C00 
2. Avec hex_loader charger self_eeprog. Celui-ci ce charge à l'adresse 0x8000. Ce programme ne peut foncionner à partir de l'EEPROM, son exécution 
doit-être complètement à partir de la RAM pour ne pas affecter la programmation.  
3. Utiliser Send RAW file de GTKTerm pour programmer l'EEPROM avec le programme désiré. 

La swtich **MP** doit-être à **OFF** pour que l'opération réussisse.  Attention de ne pas écraser un des 3 programmes déjà installé dans l'EEPROM. 

## NOTE 
La configuration du port sérielle dans GTKTerm doit-être modifiée. Le délais interligne n'est plus utilisé, il est remplacé par un caractère de contrôle.

![configuration GTK term](docs/config_GTKterm.png)

### 2026-12-09 
Un affichage LCD monochrome de 128x64 pixels à été ajouté au circuit. 
![schématique display](docs/elf+schematic_lcd_display.png)
![photo](docs/lcd_display.png)
