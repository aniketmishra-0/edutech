import '../models/edtech_models.dart';

class MockData {
  static const List<ExamTarget> exams = [
    ExamTarget(
      id: 'jee',
      name: 'JEE Main & Adv',
      shortName: 'JEE',
      subtitle: 'Engineering Entrance',
    ),
    ExamTarget(
      id: 'neet',
      name: 'NEET UG',
      shortName: 'NEET',
      subtitle: 'Medical Entrance',
    ),
    ExamTarget(
      id: 'ssc',
      name: 'SSC CGL',
      shortName: 'SSC',
      subtitle: 'Tier 1 + Tier 2',
    ),
    ExamTarget(
      id: 'upsc',
      name: 'UPSC CSE',
      shortName: 'UPSC',
      subtitle: 'Prelims & Mains',
    ),
  ];

  static const List<BatchCourse> batches = [
    BatchCourse(
      id: 'lakshya-jee',
      title: 'Lakshya JEE 2027',
      subtitle: 'Complete Class 12 + JEE Main & Advanced live cohort',
      examId: 'jee',
      subjects: ['Physics', 'Chemistry', 'Maths'],
      facultyName: 'Alakh Verma & Team',
      facultyInitials: 'AV',
      price: 4200,
      originalPrice: 7999,
      isFree: false,
      rating: 4.9,
      studentsLabel: '1.8L students',
      dppCount: 185,
      testCount: 42,
      language: 'Hinglish',
      startDate: 'Live Daily · 6:00 PM',
      isLiveNow: true,
      lectures: [
        Lecture(
          id: 'lec-1',
          title: 'Electrostatics 04 · Gauss Law & Flux',
          duration: '1h 24m',
          chapter: 'Electrostatics',
          faculty: 'Alakh Verma',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Complete derivation of Gauss law, symmetry tricks for spheres/cylinders, and 8 JEE Advanced PYQs solved live.',
          isLive: true,
        ),
        Lecture(
          id: 'lec-2',
          title: 'Electrostatics 03 · Electric Dipole Torque',
          duration: '1h 12m',
          chapter: 'Electrostatics',
          faculty: 'Alakh Verma',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Potential energy of an electric dipole, stable vs unstable equilibrium, and axial/equatorial field shortcuts.',
        ),
        Lecture(
          id: 'lec-3',
          title: 'Matrices & Determinants · Rank Shortcuts',
          duration: '58m',
          chapter: 'Algebra',
          faculty: 'Raghav Joshi',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Cayley-Hamilton applications, adjoint identities, and fast evaluation of JEE Main determinant patterns.',
        ),
        Lecture(
          id: 'lec-4',
          title: 'Organic Reaction Mechanisms · SN1 vs SN2',
          duration: '1h 08m',
          chapter: 'Haloalkanes',
          faculty: 'Meera Kulkarni',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Stereochemistry inversion/retention, solvent effects, carbocation rearrangement traps, and NCERT highlights.',
        ),
      ],
    ),
    BatchCourse(
      id: 'arjuna-neet',
      title: 'Arjuna NEET 2027',
      subtitle: 'NCERT-line-by-line mastery with daily video solutions',
      examId: 'neet',
      subjects: ['Biology', 'Physics', 'Chemistry'],
      facultyName: 'Dr. Kavya Nair',
      facultyInitials: 'KN',
      price: 3800,
      originalPrice: 6999,
      isFree: false,
      rating: 4.9,
      studentsLabel: '2.4L students',
      dppCount: 210,
      testCount: 48,
      language: 'Hinglish',
      startDate: 'Live Daily · 4:30 PM',
      isLiveNow: true,
      lectures: [
        Lecture(
          id: 'lec-n1',
          title: 'Cell Cycle & Division · Meiosis Traps',
          duration: '1h 18m',
          chapter: 'Cell Biology',
          faculty: 'Dr. Kavya Nair',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Every high-yield NCERT diagram and chromosome-count formula asked in the last 10 NEET papers.',
          isLive: true,
        ),
        Lecture(
          id: 'lec-n2',
          title: 'Kinematics Graphs Made Effortless',
          duration: '54m',
          chapter: 'Kinematics',
          faculty: 'Siddharth Rao',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Converting v-t to x-t and a-t graphs in seconds without heavy integration.',
        ),
      ],
    ),
    BatchCourse(
      id: 'sprint-free',
      title: 'One-Shot Revision Sprint',
      subtitle: 'Free high-weightage marathon lectures + PDF mind maps',
      examId: 'jee',
      subjects: ['Physics', 'Chemistry', 'Maths'],
      facultyName: 'SoftPrep Mentors',
      facultyInitials: 'SP',
      price: 0,
      originalPrice: 0,
      isFree: true,
      rating: 4.8,
      studentsLabel: '3.1L students',
      dppCount: 64,
      testCount: 16,
      language: 'English / Hinglish',
      startDate: 'Self-paced + Weekly Live',
      lectures: [
        Lecture(
          id: 'lec-f1',
          title: 'Modern Physics in 90 Minutes',
          duration: '1h 32m',
          chapter: 'Modern Physics',
          faculty: 'Devansh Iyer',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Photoelectric effect, Bohr model, de Broglie wavelength, and nuclear binding energy formula sprint.',
        ),
        Lecture(
          id: 'lec-f2',
          title: 'Chemical Bonding · VSEPR & MOT',
          duration: '1h 15m',
          chapter: 'Inorganic Chem',
          faculty: 'Meera Kulkarni',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Bond order, magnetic character, dipole moment exceptions, and hybridization rapid-fire drills.',
        ),
      ],
    ),
    BatchCourse(
      id: 'ssc-master',
      title: 'SSC CGL Officer Batch',
      subtitle: 'Quant, Reasoning, English & Static GK with speed drills',
      examId: 'ssc',
      subjects: ['Quant', 'Reasoning', 'English', 'GK'],
      facultyName: 'Pranav Sharma',
      facultyInitials: 'PS',
      price: 1499,
      originalPrice: 3999,
      isFree: false,
      rating: 4.8,
      studentsLabel: '1.4L students',
      dppCount: 140,
      testCount: 65,
      language: 'Hinglish',
      startDate: 'Live Mon–Sat · 7:30 PM',
      lectures: [
        Lecture(
          id: 'lec-s1',
          title: 'Percentage & Ratio 10-Second Tricks',
          duration: '52m',
          chapter: 'Arithmetic',
          faculty: 'Pranav Sharma',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Fraction equivalents, successive change shortcuts, and Tier-2 data interpretation sets.',
        ),
        Lecture(
          id: 'lec-s2',
          title: 'Syllogism & Coding-Decoding Speed Set',
          duration: '46m',
          chapter: 'Reasoning',
          faculty: 'Neha Bansal',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Zero-error Venn diagram approach to tackle 25 reasoning questions in under 12 minutes.',
        ),
      ],
    ),
    BatchCourse(
      id: 'upsc-parakram',
      title: 'Parakram UPSC Foundation',
      subtitle: 'GS Prelims + Mains answer writing & daily current affairs',
      examId: 'upsc',
      subjects: ['Polity', 'Economy', 'History', 'CSAT'],
      facultyName: 'Ananya Deshmukh',
      facultyInitials: 'AD',
      price: 6999,
      originalPrice: 12999,
      isFree: false,
      rating: 4.9,
      studentsLabel: '78K students',
      dppCount: 120,
      testCount: 38,
      language: 'English',
      startDate: 'Live Daily · 8:00 AM',
      lectures: [
        Lecture(
          id: 'lec-u1',
          title: 'Fundamental Rights · Articles 12–35',
          duration: '1h 26m',
          chapter: 'Indian Polity',
          faculty: 'Ananya Deshmukh',
          hasDpp: true,
          hasNotes: true,
          summary:
              'Landmark Supreme Court judgments, writ jurisdiction, and Prelims elimination strategy.',
        ),
      ],
    ),
  ];

  static const List<LiveClassItem> liveClasses = [
    LiveClassItem(
      id: 'live-1',
      batchId: 'lakshya-jee',
      title: 'Gauss Law & Flux Problem Marathon',
      subject: 'Physics',
      faculty: 'Alakh Verma',
      facultyInitials: 'AV',
      timeLabel: 'LIVE NOW',
      watchingCount: '14.2k watching',
      isLiveNow: true,
    ),
    LiveClassItem(
      id: 'live-2',
      batchId: 'arjuna-neet',
      title: 'Cell Division & NCERT Trap Quiz',
      subject: 'Biology',
      faculty: 'Dr. Kavya Nair',
      facultyInitials: 'KN',
      timeLabel: 'LIVE NOW',
      watchingCount: '9.8k watching',
      isLiveNow: true,
    ),
    LiveClassItem(
      id: 'live-3',
      batchId: 'ssc-master',
      title: 'SSC Tier-1 Quant Mock Discussion',
      subject: 'Quant',
      faculty: 'Pranav Sharma',
      facultyInitials: 'PS',
      timeLabel: '7:30 PM',
      watchingCount: '4.1k notified',
      isLiveNow: false,
    ),
  ];

  static const List<MockTest> mockTests = [
    MockTest(
      id: 'test-jee-live',
      title: 'All India JEE Main Live Test #08',
      examId: 'jee',
      category: TestCategory.live,
      durationMinutes: 15,
      totalMarks: 24,
      difficulty: 'Moderate',
      attemptsLabel: '82.4k attempted',
      syllabusTag: 'PCM Mixed',
      questions: [
        Question(
          id: 'q1',
          subject: 'Physics',
          text:
              'Two point charges +q and −q are placed at distance 2a apart. What is the electric field intensity at the midpoint between them?',
          options: [
            'Zero',
            'kq / a² directed toward −q',
            '2kq / a² directed toward −q',
            'kq / 2a² directed toward +q',
          ],
          correctIndex: 2,
          explanation:
              'At the midpoint (distance a from each charge), both fields point from +q to −q. Therefore E = kq/a² + kq/a² = 2kq/a² toward −q.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'q2',
          subject: 'Chemistry',
          text:
              'Which of the following molecules has a non-zero dipole moment?',
          options: ['BF₃', 'CO₂', 'CCl₄', 'NH₃'],
          correctIndex: 3,
          explanation:
              'BF₃ (trigonal planar), CO₂ (linear), and CCl₄ (tetrahedral) are symmetrical with zero net dipole. NH₃ is trigonal pyramidal with a lone pair, giving μ ≠ 0.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'q3',
          subject: 'Maths',
          text:
              'If f(x) = x³ − 3x + 2, what is the local minimum value of f(x)?',
          options: ['0', '2', '4', '−2'],
          correctIndex: 0,
          explanation:
              "f'(x) = 3x² − 3 = 0 gives x = ±1. f''(1) = 6 > 0 (local min). So f(1) = 1 − 3 + 2 = 0.",
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'q4',
          subject: 'Physics',
          text:
              'The de Broglie wavelength of an electron accelerated through potential difference V volts is approximately:',
          options: ['12.27 / √V Å', '1.227 / V Å', '6.626 / √V Å', '12.27 × √V Å'],
          correctIndex: 0,
          explanation:
              'Using λ = h / √(2meV) and substituting constants for an electron gives λ ≈ 12.27 / √V Å.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'q5',
          subject: 'Chemistry',
          text:
              'According to Molecular Orbital Theory, which species has the highest bond order?',
          options: ['O₂⁻', 'O₂', 'O₂⁺', 'O₂²⁻'],
          correctIndex: 2,
          explanation:
              'Bond orders are: O₂²⁻ (1.0), O₂⁻ (1.5), O₂ (2.0), and O₂⁺ (2.5). Removing an antibonding electron increases bond order.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'q6',
          subject: 'Maths',
          text:
              'The value of lim (x → 0) [sin(5x) / (3x)] is equal to:',
          options: ['3 / 5', '5 / 3', '1', '0'],
          correctIndex: 1,
          explanation:
              'Rewrite as (5/3) · [sin(5x)/(5x)]. As x → 0, sin(5x)/(5x) → 1, leaving 5/3.',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
    MockTest(
      id: 'test-ssc-full',
      title: 'SSC CGL Tier-1 Rapid Mock #14',
      examId: 'ssc',
      category: TestCategory.fullMock,
      durationMinutes: 10,
      totalMarks: 20,
      difficulty: 'Easy–Mod',
      attemptsLabel: '1.1L attempted',
      syllabusTag: 'Quant + Reasoning + GK',
      questions: [
        Question(
          id: 's1',
          subject: 'Quant',
          text:
              'A price is increased by 20% and then decreased by 20%. What is the net percentage change?',
          options: ['No change', '2% increase', '4% decrease', '4% increase'],
          correctIndex: 2,
          explanation:
              'Successive change = a + b + ab/100 = 20 − 20 − 400/100 = −4% (a 4% decrease).',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 's2',
          subject: 'Reasoning',
          text: 'Find the missing number in the series: 3, 7, 15, 31, ?',
          options: ['47', '59', '63', '64'],
          correctIndex: 2,
          explanation:
              'Each term follows 2n + 1: 3→7→15→31→(2×31+1) = 63.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 's3',
          subject: 'English',
          text: 'Choose the synonym most similar in meaning to "PRAGMATIC".',
          options: ['Idealistic', 'Practical', 'Stubborn', 'Careless'],
          correctIndex: 1,
          explanation:
              'Pragmatic means dealing with things sensibly and realistically, so Practical is the closest synonym.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 's4',
          subject: 'GK',
          text:
              'Which Article of the Indian Constitution abolishes "Untouchability"?',
          options: ['Article 14', 'Article 16', 'Article 17', 'Article 21'],
          correctIndex: 2,
          explanation:
              'Article 17 abolishes untouchability and forbids its practice in any form.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 's5',
          subject: 'Quant',
          text:
              'If the ratio of speed of A and B is 3:4, what is the ratio of time taken by them for the same distance?',
          options: ['3 : 4', '4 : 3', '9 : 16', '16 : 9'],
          correctIndex: 1,
          explanation:
              'For constant distance, time is inversely proportional to speed: 1/3 : 1/4 = 4 : 3.',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
    MockTest(
      id: 'test-pyq-2025',
      title: 'JEE Main 2025 · Jan Shift 1 PYQ',
      examId: 'jee',
      category: TestCategory.pyq,
      durationMinutes: 12,
      totalMarks: 16,
      difficulty: 'Moderate',
      attemptsLabel: '95.1k attempted',
      syllabusTag: 'Previous Year Paper',
      questions: [
        Question(
          id: 'p1',
          subject: 'Physics',
          text:
              'A body starts from rest with uniform acceleration 2 m/s². Distance covered in the 4th second is:',
          options: ['7 m', '8 m', '9 m', '16 m'],
          correctIndex: 0,
          explanation: 'sₙ = u + a(2n − 1)/2 = 0 + 2(7)/2 = 7 m.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'p2',
          subject: 'Chemistry',
          text: 'The pH of a 0.001 M HCl aqueous solution at 25°C is:',
          options: ['1', '2', '3', '4'],
          correctIndex: 2,
          explanation:
              'HCl is a strong acid: [H⁺] = 10⁻³ M, so pH = −log₁₀(10⁻³) = 3.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'p3',
          subject: 'Maths',
          text: 'The number of diagonals in a regular octagon is:',
          options: ['16', '20', '24', '28'],
          correctIndex: 1,
          explanation: 'n(n − 3)/2 = 8 × 5 / 2 = 20 diagonals.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'p4',
          subject: 'Physics',
          text: 'Dimensional formula of Planck’s constant (h) is:',
          options: ['[ML²T⁻¹]', '[MLT⁻¹]', '[ML²T⁻²]', '[ML⁻¹T⁻²]'],
          correctIndex: 0,
          explanation:
              'E = hν ⇒ h = E/ν = [ML²T⁻²] / [T⁻¹] = [ML²T⁻¹].',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
    MockTest(
      id: 'test-sectional-phy',
      title: 'Electrostatics Sectional Drill',
      examId: 'jee',
      category: TestCategory.sectional,
      durationMinutes: 8,
      totalMarks: 12,
      difficulty: 'Hard',
      attemptsLabel: '41.3k attempted',
      syllabusTag: 'Chapter Test',
      questions: [
        Question(
          id: 'e1',
          subject: 'Physics',
          text:
              'Work done in moving a charge of 2 C between two points with potential difference 15 V is:',
          options: ['7.5 J', '15 J', '30 J', '60 J'],
          correctIndex: 2,
          explanation: 'W = q · ΔV = 2 C × 15 V = 30 J.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'e2',
          subject: 'Physics',
          text:
              'Three capacitors of 3 μF each are connected in series. Their equivalent capacitance is:',
          options: ['1 μF', '3 μF', '6 μF', '9 μF'],
          correctIndex: 0,
          explanation: 'For n identical capacitors in series, Ceq = C/n = 3/3 = 1 μF.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'e3',
          subject: 'Physics',
          text:
              'Inside a hollow conducting sphere in electrostatic equilibrium, the electric field is:',
          options: ['Maximum at center', 'Constant non-zero', 'Zero everywhere', 'Proportional to r'],
          correctIndex: 2,
          explanation:
              'All excess charge resides on the outer surface; enclosed charge inside is zero, so E = 0.',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
    MockTest(
      id: 'test-neet-grand',
      title: 'NEET UG Grand Test #05 (NCERT)',
      examId: 'neet',
      category: TestCategory.fullMock,
      durationMinutes: 10,
      totalMarks: 16,
      difficulty: 'Moderate',
      attemptsLabel: '1.3L attempted',
      syllabusTag: 'Bio + Phy + Chem',
      questions: [
        Question(
          id: 'n1',
          subject: 'Biology',
          text:
              'Crossing over during meiosis takes place in which substage of Prophase I?',
          options: ['Leptotene', 'Zygotene', 'Pachytene', 'Diplotene'],
          correctIndex: 2,
          explanation:
              'Recombination nodules and crossing over occur in Pachytene via recombinase.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'n2',
          subject: 'Biology',
          text:
              'Which organelle packages materials to be delivered to intracellular targets or secreted?',
          options: ['Ribosome', 'Golgi apparatus', 'Peroxisome', 'Centrosome'],
          correctIndex: 1,
          explanation:
              'The Golgi apparatus modifies, packages, and dispatches proteins and lipids.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'n3',
          subject: 'Physics',
          text: 'The SI unit of magnetic flux is:',
          options: ['Tesla', 'Weber', 'Henry', 'Gauss'],
          correctIndex: 1,
          explanation:
              'Magnetic flux Φ = B · A has SI unit Weber (1 Wb = 1 T·m²).',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'n4',
          subject: 'Chemistry',
          text:
              'Which hormone is secreted by the beta cells of the Islets of Langerhans?',
          options: ['Glucagon', 'Insulin', 'Adrenaline', 'Cortisol'],
          correctIndex: 1,
          explanation:
              'Beta cells secrete insulin (lowers blood glucose); alpha cells secrete glucagon.',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
    MockTest(
      id: 'test-upsc-polity',
      title: 'UPSC Prelims · Indian Polity Set',
      examId: 'upsc',
      category: TestCategory.sectional,
      durationMinutes: 8,
      totalMarks: 12,
      difficulty: 'Hard',
      attemptsLabel: '54.8k attempted',
      syllabusTag: 'GS Paper I',
      questions: [
        Question(
          id: 'u1',
          subject: 'Polity',
          text:
              'Which Writ is issued to command a public official to perform a mandatory duty?',
          options: ['Habeas Corpus', 'Mandamus', 'Quo Warranto', 'Certiorari'],
          correctIndex: 1,
          explanation:
              'Mandamus ("we command") directs a public authority to perform its legal duty.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'u2',
          subject: 'Polity',
          text:
              'The Directive Principles of State Policy (DPSP) were borrowed from the Constitution of:',
          options: ['USA', 'UK', 'Ireland', 'Canada'],
          correctIndex: 2,
          explanation:
              'DPSPs (Part IV, Articles 36–51) were inspired by the Irish Constitution.',
          marks: 4,
          negativeMarks: 1,
        ),
        Question(
          id: 'u3',
          subject: 'Polity',
          text:
              'Who presides over a joint sitting of both Houses of Parliament?',
          options: [
            'President',
            'Vice President',
            'Speaker of Lok Sabha',
            'Chief Justice of India',
          ],
          correctIndex: 2,
          explanation:
              'Under Article 118(4), the Speaker of Lok Sabha presides over a joint sitting.',
          marks: 4,
          negativeMarks: 1,
        ),
      ],
    ),
  ];

  static const List<Flashcard> flashcards = [
    Flashcard(
      id: 'fc-1',
      subject: 'Physics',
      topic: 'Electrostatics',
      front: 'Gauss’s Law in integral form',
      back: 'Total electric flux through any closed surface equals enclosed charge divided by ε₀.',
      formula: '∮ E · dA = q_in / ε₀',
    ),
    Flashcard(
      id: 'fc-2',
      subject: 'Chemistry',
      topic: 'Physical Chem',
      front: 'Nernst Equation at 298 K',
      back: 'Relates cell potential under non-standard conditions to standard potential and reaction quotient Q.',
      formula: 'E = E° − (0.0591 / n) log₁₀ Q',
    ),
    Flashcard(
      id: 'fc-3',
      subject: 'Maths',
      topic: 'Calculus',
      front: 'Integration by Parts (ILATE)',
      back: 'Pick u in priority order: Inverse, Logarithmic, Algebraic, Trigonometric, Exponential.',
      formula: '∫ u dv = uv − ∫ v du',
    ),
    Flashcard(
      id: 'fc-4',
      subject: 'Quant',
      topic: 'Compound Interest',
      front: '2-Year Difference between CI and SI',
      back: 'Instant shortcut for SSC & Banking problems without expanding the full formula.',
      formula: 'CI − SI = P × (R / 100)²',
    ),
  ];

  static const List<DoubtItem> initialDoubts = [
    DoubtItem(
      id: 'd-1',
      author: 'Rohan Mehta',
      authorInitials: 'RM',
      subject: 'Physics',
      question:
          'Why is the electric field zero inside a charged spherical shell even if outside charges are present?',
      answer:
          'Induced charges redistribute on the conductor’s outer surface to completely cancel the external field inside the cavity (electrostatic shielding).',
      answeredBy: 'Alakh Verma · Faculty',
      timeAgo: '12m ago',
      upvotes: 48,
    ),
    DoubtItem(
      id: 'd-2',
      author: 'Sneha Patel',
      authorInitials: 'SP',
      subject: 'Chemistry',
      question:
          'In SN1 reactions, why do we get a racemic mixture even though the carbocation is planar?',
      answer:
          'Because the planar sp² carbocation can be attacked from both the front and rear faces with nearly equal probability, yielding both enantiomers.',
      answeredBy: 'Meera Kulkarni · Faculty',
      timeAgo: '1h ago',
      upvotes: 31,
    ),
    DoubtItem(
      id: 'd-3',
      author: 'Vikram Singh',
      authorInitials: 'VS',
      subject: 'Maths',
      question:
          'Shortcut to check if a 3×3 matrix is invertible without expanding the whole determinant?',
      answer:
          'Quickly check if any two rows/columns are identical or scalar multiples, or if one row is a linear combination of the others—then det(A) = 0 immediately.',
      answeredBy: 'Raghav Joshi · Faculty',
      timeAgo: '3h ago',
      upvotes: 22,
    ),
  ];

  static const List<StudyNote> notes = [
    StudyNote(
      id: 'n-1',
      title: 'Electrostatics Complete Formula Sheet',
      subject: 'Physics',
      pages: 12,
      sizeLabel: '2.4 MB',
      tag: 'Mind Map',
    ),
    StudyNote(
      id: 'n-2',
      title: 'Organic Named Reactions Handbook',
      subject: 'Chemistry',
      pages: 24,
      sizeLabel: '4.1 MB',
      tag: 'Handwritten',
    ),
    StudyNote(
      id: 'n-3',
      title: 'Calculus Top 50 PYQ Patterns',
      subject: 'Maths',
      pages: 18,
      sizeLabel: '3.2 MB',
      tag: 'DPP PDF',
    ),
    StudyNote(
      id: 'n-4',
      title: 'Indian Polity Articles 1–51 Cheat Sheet',
      subject: 'Polity',
      pages: 9,
      sizeLabel: '1.6 MB',
      tag: 'Quick Revision',
    ),
  ];
}
