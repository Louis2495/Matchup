import Foundation
#if canImport(MatchupCore)
import MatchupCore
#endif

extension Game {
    func questions() -> [Question] {
        let bank: [Question]
        switch self {
        case .general:
            bank = [
                Question("Which instrument has black and white keys?", ["Trumpet", "Piano", "Violin", "Drum"], 1),
                Question("How many sides does a hexagon have?", ["Five", "Seven", "Six", "Eight"], 2),
                Question("What do bees collect to make honey?", ["Nectar", "Sap", "Seeds", "Moss"], 0),
                Question("What is the main ingredient in guacamole?", ["Cucumber", "Pea", "Lime", "Avocado"], 3),
                Question("Which material is made by firing clay?", ["Paper", "Ceramic", "Steel", "Rubber"], 1),
                Question("What is a group of lions called?", ["A herd", "A school", "A pride", "A flock"], 2),
                Question("Which game uses a shuttlecock?", ["Squash", "Badminton", "Tennis", "Cricket"], 1),
                Question("Which ingredient makes bread dough rise?", ["Salt", "Butter", "Yeast", "Oil"], 2)
            ]
        case .geography:
            bank = [
                Question("Which ocean borders Chile?", ["Indian", "Pacific", "Atlantic", "Arctic"], 1),
                Question("Which city is the capital of New Zealand?", ["Auckland", "Dunedin", "Wellington", "Queenstown"], 2),
                Question("Mount Kilimanjaro is in which country?", ["Tanzania", "Kenya", "Ethiopia", "Uganda"], 0),
                Question("Which continent contains the most countries?", ["Europe", "Asia", "South America", "Africa"], 3),
                Question("Which river flows through Budapest?", ["Rhine", "Danube", "Seine", "Thames"], 1),
                Question("Which country shares the island of Hispaniola with Haiti?", ["Cuba", "Jamaica", "Dominican Republic", "Belize"], 2),
                Question("Which country contains the city of Porto?", ["Spain", "Portugal", "Italy", "Greece"], 1),
                Question("Which sea separates Egypt from Saudi Arabia?", ["Black Sea", "Baltic Sea", "Red Sea", "Caspian Sea"], 2)
            ]
        case .science:
            bank = [
                Question("What gas makes up most of Earth’s atmosphere?", ["Oxygen", "Nitrogen", "Helium", "Carbon dioxide"], 1),
                Question("Which cell structure contains most human DNA?", ["Ribosome", "Cell membrane", "Nucleus", "Golgi apparatus"], 2),
                Question("Which planet is closest to the Sun?", ["Mercury", "Mars", "Venus", "Earth"], 0),
                Question("What is the chemical symbol for sodium?", ["S", "So", "Sd", "Na"], 3),
                Question("Which force keeps a satellite in orbit?", ["Friction", "Gravity", "Magnetism", "Buoyancy"], 1),
                Question("What do whales use to breathe?", ["Gills", "Skin", "Lungs", "Fins"], 2),
                Question("Sound travels fastest through which material?", ["Air", "Steel", "Water", "A vacuum"], 1),
                Question("What is the hardest natural mineral on the Mohs scale?", ["Quartz", "Topaz", "Diamond", "Corundum"], 2)
            ]
        case .trueFalse:
            let answers = ["True", "False"]
            bank = [
                Question("An octopus has three hearts.", answers, 0),
                Question("Venus is farther from the Sun than Earth.", answers, 1),
                Question("Water expands when it freezes at normal pressure.", answers, 0),
                Question("All mammals give birth to live young.", answers, 1),
                Question("A triangle needs three straight sides.", answers, 0),
                Question("Australia is larger than Asia by land area.", answers, 1),
                Question("The Moon rotates on its axis.", answers, 0),
                Question("A compass needle always points to geographic north.", answers, 1)
            ]

        case .movies:
            bank = [
                Question("Which department creates clothing for the cast?", ["Editing", "Costume", "Sound", "Locations"], 1),
                Question("Which film features an island theme park full of dinosaurs?", ["Jaws", "Jurassic Park", "King Kong", "The Lost City"], 1),
                Question("Who directed Spirited Away?", ["Hayao Miyazaki", "Akira Kurosawa", "Ang Lee", "Makoto Shinkai"], 0),
                Question("Which kind of shot shows details on a character’s face?", ["Wide shot", "Overhead shot", "Close-up", "Establishing shot"], 2),
                Question("Which film features a food-loving rat in Paris?", ["Cars", "Up", "Wall-E", "Ratatouille"], 3),
                Question("Which awards are nicknamed the Oscars?", ["Golden Globes", "Academy Awards", "Emmys", "Tonys"], 1)
            ]
        case .music:
            bank = [
                Question("Which instrument normally has six strings?", ["Trumpet", "Violin", "Guitar", "Flute"], 2),
                Question("What does pianissimo ask a musician to do?", ["Play very softly", "Play quickly", "Repeat a section", "Change instruments"], 0),
                Question("Which genre emerged in Jamaica in the late 1960s?", ["Bluegrass", "Flamenco", "Reggae", "Polka"], 2),
                Question("Which instrument’s sound comes from a vibrating reed?", ["Triangle", "Clarinet", "Timpani", "Harp"], 1),
                Question("Which clef often marks the lower staff in piano music?", ["Treble", "Alto", "Percussion", "Bass"], 3),
                Question("What term describes the speed of a piece?", ["Pitch", "Tempo", "Timbre", "Harmony"], 1)
            ]
        case .sports:
            bank = [
                Question("How many players per basketball team are on court during standard play?", ["Four", "Five", "Six", "Seven"], 1),
                Question("Which sport uses a pommel horse?", ["Cycling", "Wrestling", "Gymnastics", "Rowing"], 2),
                Question("What is a perfect score game in ten-pin bowling?", ["100", "200", "250", "300"], 3),
                Question("What surfaces are used at Wimbledon?", ["Grass courts", "Clay courts", "Wood courts", "Sand courts"], 0),
                Question("Which sport uses terms such as birdie and eagle?", ["Golf", "Cricket", "Rugby", "Fencing"], 0),
                Question("How many points is a try worth in rugby union?", ["Two", "Three", "Five", "Seven"], 2)
            ]
        case .history:
            bank = [
                Question("The city of Pompeii was buried by which volcano?", ["Etna", "Vesuvius", "Stromboli", "Krakatoa"], 1),
                Question("In which year did Apollo 11 land on the Moon?", ["1959", "1965", "1969", "1975"], 2),
                Question("Which ancient civilization built Machu Picchu?", ["Inca", "Roman", "Maya", "Phoenician"], 0),
                Question("Which country held the first modern Olympic Games in 1896?", ["France", "Greece", "Italy", "Switzerland"], 1),
                Question("Who was the first woman to win a Nobel Prize?", ["Ada Lovelace", "Marie Curie", "Jane Addams", "Bertha von Suttner"], 1),
                Question("The Magna Carta was agreed to in which century?", ["11th", "13th", "15th", "17th"], 1)
            ]
        case .shapes:
            bank = [
                Question("shape:australia", ["Australia", "Brazil", "India", "Spain"], 0),
                Question("shape:italy", ["Greece", "Italy", "France", "Croatia"], 1),
                Question("shape:chile", ["Peru", "Vietnam", "Chile", "Norway"], 2),
                Question("shape:iceland", ["Iceland", "Sri Lanka", "Ireland", "Cuba"], 0),
                Question("shape:madagascar", ["Indonesia", "Madagascar", "New Zealand", "Portugal"], 1),
                Question("shape:egypt", ["Libya", "Algeria", "Egypt", "Chad"], 2)
            ]
        case .logos:
            bank = [
                Question("logo:rings", ["Toyota", "Audi", "Volvo", "Ford"], 1),
                Question("logo:target", ["Costco", "IKEA", "Target", "Kroger"], 2),
                Question("logo:diamonds", ["Mitsubishi", "Subaru", "Mazda", "Suzuki"], 0),
                Question("logo:windows", ["Mozilla", "Microsoft", "Google", "Notion"], 1),
                Question("logo:swirl", ["Pinterest", "Spotify", "Slack", "PayPal"], 1),
                Question("logo:shell", ["Shell", "BP", "Chevron", "Exxon"], 0)
            ]
        case .flags:
            bank = [
                Question("🇧🇷", ["Brazil", "Portugal", "Mexico", "Argentina"], 0),
                Question("🇯🇵", ["Laos", "South Korea", "Bangladesh", "Japan"], 3),
                Question("🇰🇪", ["Kenya", "Jamaica", "Ghana", "Nigeria"], 0),
                Question("🇸🇪", ["Finland", "Norway", "Sweden", "Denmark"], 2),
                Question("🇨🇱", ["Cuba", "Chile", "Panama", "Costa Rica"], 1),
                Question("🇿🇦", ["Botswana", "South Africa", "Namibia", "Zimbabwe"], 1)
            ]
        case .movieEmoji:
            bank = [
                Question("🚢🧊💔", ["Titanic", "Jaws", "Moana", "Finding Nemo"], 0),
                Question("🦁👑", ["Madagascar", "The Lion King", "The Jungle Book", "Zootopia"], 1),
                Question("🐀👨‍🍳🇫🇷", ["Babe", "Paddington", "Ratatouille", "Chef"], 2),
                Question("🦖🧬🏝️", ["Cast Away", "Jurassic Park", "Godzilla", "King Kong"], 1),
                Question("🎈🏠👴", ["Inside Out", "The Incredibles", "Toy Story", "Up"], 3),
                Question("👠🎃🕛", ["Snow White", "Cinderella", "Sleeping Beauty", "Frozen"], 1)
            ]
        case .quotes:
            bank = [
                Question("“To be, or not to be, that is the ___.”", ["Answer", "Question", "Rule", "Plan"], 1),
                Question("“A thing of beauty is a joy ___.”", ["Tonight", "Often", "For ever", "To find"], 2),
                Question("“Hope is the thing with ___.”", ["Feathers", "Roots", "Rain", "Music"], 0),
                Question("“All the world’s a ___.”", ["Map", "Play", "Stage", "Book"], 2),
                Question("“I contain ___.”", ["Oceans", "Multitudes", "Dreams", "Secrets"], 1),
                Question("“The child is father of the ___.”", ["Future", "Man", "World", "Home"], 1)
            ]
        case .songs:
            bank = [
                Question("In this round, a boat moves gently down a stream.", ["Row, Row, Row Your Boat", "Auld Lang Syne", "Amazing Grace", "This Old Man"], 0),
                Question("A child wonders about a tiny light above the world.", ["London Bridge", "Twinkle, Twinkle, Little Star", "Frère Jacques", "Greensleeves"], 1),
                Question("This New Year’s tune asks whether old acquaintances should be forgotten.", ["Jingle Bells", "Auld Lang Syne", "Danny Boy", "Amazing Grace"], 1),
                Question("A sleeper is called to ring morning bells in this French round.", ["Alouette", "Frère Jacques", "Greensleeves", "Scarborough Fair"], 1),
                Question("The singer of this American folk song misses a home where buffalo roam.", ["Home on the Range", "Shenandoah", "Oh! Susanna", "My Bonnie Lies Over the Ocean"], 0),
                Question("This English folk ballad names parsley, sage, rosemary, and thyme.", ["Danny Boy", "Greensleeves", "Scarborough Fair", "Wild Mountain Thyme"], 2)
            ]
        case .math:
            return (0..<8).map { _ in
                let left = Int.random(in: 3...13)
                let right = Int.random(in: 3...13)
                let multiply = Bool.random()
                let answer = multiply ? left * right : left + right
                let options = [answer, answer + 2, answer - 3, answer + 5].shuffled()
                return Question("\(left) \(multiply ? "×" : "+") \(right) = ?", options.map(String.init), options.firstIndex(of: answer)!)
            }
        default:
            preconditionFailure("Board games do not have question banks")
        }
        return bank.shuffled().prefix(6).map { question in
            guard self != .trueFalse else { return question }
            let choices = question.choices.shuffled()
            let correct = question.choices[question.answer]
            return Question(question.prompt, choices, choices.firstIndex(of: correct)!)
        }
    }
}
