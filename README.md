# FlappySanta

Ett flappy-spel där du styr tomten, släden och renen mellan hus, träd och flygande saker.
Godot 4.8, GDScript.

## Spela
Öppna `project.godot` i Godot och tryck F5. Flyg med mellanslag, klick eller tryck på skärmen.

## Skärmformat
Spelet körs alltid liggande. Basytan är 1067×600, och bredare skärmar (t.ex. mobiler) visar mer av banan.
Skärmar smalare än 4:3 får svarta kanter.

## Byta till dina egna teckningar
Släden (med tomten) och renen är två separata bilder.

1. Lägg bilderna i `assets/`, t.ex. `tomte.png` och `ren.png` (genomskinlig bakgrund, vända åt höger).
2. Öppna `scenes/sleigh.tscn` respektive `scenes/reindeer.tscn` och dra in bilden i **Texture** på `Sprite2D`.
3. Flytta `ReinPoint` dit tömmen ska sitta (tomtens hand och renens halsband).
4. Justera `CollisionShape2D` så att den täcker figuren.
   Slå på **Debug > Visible Collision Shapes** för att se den när spelet körs.

Storleken styrs av `Display Width` på varje figur.

## Hinder
Varje hinder är en egen scen med en bild, uppdelade i `ground/` och `air/` under
`scenes/obstacles/` och `assets/obstacles/`.
Markhinder: rött hus, gult hus, gran, snögubbe. Lufthinder: helikopter, fågel, flygplan.

**Byta till en handritad bild:** öppna scenen och dra in din PNG i **Texture** på `Sprite2D`.
Krockytan räknas ut automatiskt från bildens form. Bilden ska ha genomskinlig bakgrund, vara
beskuren tätt och, för markhinder, gå ända ner till underkanten. Flygande saker vänds åt vänster.
Storleken styrs av `Display Width` på scenens översta nod, och flygande sakers egen fart av
`Fly Speed` (fågel 40, helikopter 100, flygplan 190 px/s utöver skärmens rullning).

**Lägga till ett nytt hinder:** duplicera en scen, byt bild och lägg till scenen i
`Ground Obstacles` eller `Air Obstacles` på `Main`-noden.

## Nivåer
Var 100:e meter börjar en ny nivå, upp till nivå 5 (400 m). Varje nivå ger högre fart, mindre
öppning och oftare hinder både uppe och nere. Helikoptern dyker upp från nivå 2 och flygplanet
från nivå 3. Ställ in under `Levels` på `Main`-noden, och `Min Level` på varje flygande sak
(0 är första nivån).

## Justera svårigheten
- `Main`-noden: `Scroll Speed`, `Gap Size`
- `Main`-noden: `Pixels Per Meter` (hur snabbt metrarna räknas; 60 ger 5 m/s från start)
- `Team`-noden: `Fall Gravity`, `Flap Velocity`

## Känslan i ekipaget
Du styr renen, och släden följer efter. Ställ in på `Team`-noden:
- `Follow Time`: hur trögt släden följer (sekunder, lägre är styvare)
- `Max Stretch`: hur långt isär i höjdled de får komma
- `Rein Sag`: hur mycket tömmen hänger
- `Main`-noden: `Obstacle Spacing` (avstånd mellan hindren), `Ground Only Chance`, `Air Only Chance`
