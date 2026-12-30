/// The layer that sharpens, per book (lib/models/book_sharpen.dart): a check
/// after each part of the summary, in the summary's order; one exercise;
/// two reviews; lines to take away. In the app's own words, like the
/// summaries. test/book_sharpen_test.dart holds each book's checks to its
/// summary's parts, one right answer each, a reason on every answer.
library;

import '../models/book_sharpen.dart';

typedef _O = SharpenOption;
typedef _Q = SharpenQuestion;

/// The books that sharpen, by id.
final Map<String, BookSharpen> kBookSharpen = {
  for (final BookSharpen b in _all) b.book: b,
};

/// The server's layer for a book (`sharpen.json` in its folder under
/// remote/books/), over the build's or for a book that has none; null as
/// built. Set by RemoteBooks (lib/remote/remote_books.dart).
BookSharpen? Function(String book) sharpenElsewhere = (_) => null;

/// The layer for [book], if it has one.
BookSharpen? sharpenOf(String book) =>
    sharpenElsewhere(book) ?? kBookSharpen[book];

const List<BookSharpen> _all = [
  // Morgan Housel, The Psychology of Money (2020). Eight parts.
  BookSharpen(
    book: 'the-psychology-of-money',
    checks: [
      _Q(
        'Your friend keeps all his savings in cash and won\'t invest. How do you use this chapter?',
        [
          _O(
            'Show him the numbers: shares beat cash over time.',
            'Facts rarely move a habit built on experience. Housel\'s point is that his choice makes sense from inside his history.',
          ),
          _O(
            'Ask what he lived through that made cash feel safe.',
            'Yes. "Nobody is crazy": understanding the history behind a money habit is where a useful conversation starts.',
            right: true,
          ),
          _O(
            'Leave it: money is personal.',
            'Respect is right, but the chapter is about understanding, not giving up. The question opens the door.',
          ),
        ],
      ),
      _Q(
        'A colleague made a fortune on one bold bet. What do you take from it?',
        [
          _O(
            'Copy the bet while it still works.',
            'One outcome says little about the decision. Luck and risk are the same force; you see only the lucky side.',
          ),
          _O(
            'Admire the result, but judge the decision by what else could have happened.',
            'Yes. Housel asks you to look at broad patterns and to be as wary of praising luck as of blaming bad luck.',
            right: true,
          ),
          _O(
            'Conclude bold bets are foolish.',
            'That is the same mistake in reverse: reading a rule off a single result.',
          ),
        ],
      ),
      _Q('You get a raise. Which choice follows this chapter?', [
        _O(
          'Upgrade your lifestyle to match, since you earned it.',
          'That is how "enough" keeps moving. The goalpost shifts with every raise.',
        ),
        _O(
          'Decide in advance what "enough" looks like and save the difference.',
          'Yes. Knowing when you have enough protects you from risking what you have for what you don\'t need.',
          right: true,
        ),
        _O(
          'Take bigger risks with the extra money.',
          'Risking what you need to chase what you don\'t is exactly the trap the chapter describes.',
        ),
      ]),
      _Q('Your investments fell 20% this year. What would Housel have you do?', [
        _O(
          'Sell before it gets worse.',
          'Selling interrupts compounding, which needs time more than anything else.',
        ),
        _O(
          'Treat the fall as the fee for long-term returns and stay invested.',
          'Yes. Volatility is the price of admission; compounding pays those who can sit through it.',
          right: true,
        ),
        _O(
          'Move everything to whatever did best this year.',
          'Chasing last year\'s winner swaps a long game for a short one.',
        ),
      ]),
      _Q(
        'Most of the funds in your index tracker did poorly this year, but the total still rose. What does the chapter on tails say?',
        [
          _O(
            'Something is wrong; drop the losers.',
            'Many losers are normal. A few big winners carry the whole result.',
          ),
          _O(
            'That is how it works: a small share of companies drives most of the gains.',
            'Yes. Owning broadly means owning the rare outliers that pay for everything else.',
            right: true,
          ),
          _O(
            'Pick only the future winners next time.',
            'Nobody reliably knows them in advance, which is why breadth matters.',
          ),
        ],
      ),
      _Q('A neighbour drives a new luxury car. What can you conclude?', [
        _O(
          'They are wealthy.',
          'You see what was spent. Wealth is what wasn\'t, and you can\'t see it.',
        ),
        _O(
          'Only that they had the money for a car, or borrowed it.',
          'Yes. Wealth is the hidden part: savings and investments that were not turned into things.',
          right: true,
        ),
        _O(
          'They are reckless with money.',
          'You don\'t know that either. The chapter asks you to stop reading wealth off visible spending.',
        ),
      ]),
      _Q(
        'You could take a higher-paid job with longer hours and less say over your time. What would Housel weigh most?',
        [
          _O(
            'The salary, since more money means more security.',
            'Money helps, but he ranks control over your time as its highest dividend.',
          ),
          _O(
            'How much control over your own time each choice leaves you.',
            'Yes. Control over your time predicts contentment better than income alone.',
            right: true,
          ),
          _O(
            'What friends will think of the new title.',
            'He notes that people admire the trappings, not the person. Status buys less than you expect.',
          ),
        ],
      ),
      _Q('Building your plan, how do you apply "room for error"?', [
        _O(
          'Assume the best case so the plan looks achievable.',
          'A plan that only works if nothing goes wrong will fail when something does.',
        ),
        _O(
          'Keep a cash buffer and plan for returns lower than history.',
          'Yes. A margin of safety lets you survive surprises and stay in the game long enough for compounding.',
          right: true,
        ),
        _O(
          'Avoid investing until the future is clearer.',
          'The future never gets clearer. Room for error lets you act despite uncertainty.',
        ),
      ]),
    ],
    exercise: BookExercise('Write down your "enough"', [
      'Write one sentence: the income or savings at which you would stop taking extra risk.',
      'Set up one automatic transfer to savings on payday, however small.',
      'At the end of the week, notice one purchase you skipped and what it bought you instead.',
    ]),
    reviews: [
      _Q(
        'Three days on: what does Housel say matters more than knowledge with money?',
        [
          _O('Luck', 'Luck matters, but his main claim is about behaviour.'),
          _O(
            'Behaviour',
            'Yes: how you act over decades beats what you know.',
            right: true,
          ),
          _O('Income', 'High earners go broke too; behaviour decides.'),
        ],
      ),
      _Q(
        'Two weeks on: you see a friend\'s new house and feel behind. What does the book suggest?',
        [
          _O(
            'Wealth is what you don\'t see; compare savings, not spending.',
            'Yes. The visible part is what was spent.',
            right: true,
          ),
          _O(
            'Borrow to catch up while rates are low.',
            'That moves your "enough" and adds risk you don\'t need.',
          ),
          _O(
            'Work more hours until you can match it.',
            'It buys a race with no finish line.',
          ),
        ],
      ),
    ],
    takeaways: [
      'Wealth is what I don\'t spend.',
      'I decide what "enough" is before I chase more.',
      'I plan with room for error.',
    ],
  ),

  // Benjamin Graham, The Intelligent Investor (1949). Eight parts.
  BookSharpen(
    book: 'the-intelligent-investor',
    checks: [
      _Q(
        'The market crashes and a share you own falls 30% with no change in the company. What would Graham do?',
        [
          _O(
            'Sell: the market knows something.',
            'Mr Market is moody, not wise. His price is an offer you are free to refuse.',
          ),
          _O(
            'Check the business; if it is unchanged, ignore the price or buy more.',
            'Yes. Use Mr Market\'s moods; never let them set your view of value.',
            right: true,
          ),
          _O(
            'Wait for the news to explain it.',
            'The news will invent a reason. Graham asks you to look at the business instead.',
          ),
        ],
      ),
      _Q(
        'A friend buys a share because "everyone says it will double". Investing or speculating?',
        [
          _O(
            'Investing: it is a real company.',
            'A real company can still be bought as a bet. What matters is the analysis and the price.',
          ),
          _O(
            'Speculating: there is no analysis of value or safety.',
            'Yes. Graham\'s test: thorough analysis, safety of principal, an adequate return. A tip has none.',
            right: true,
          ),
          _O(
            'It depends on whether it doubles.',
            'The outcome doesn\'t define the act. A lucky speculation is still a speculation.',
          ),
        ],
      ),
      _Q('You have no time to study companies. What does Graham suggest?', [
        _O(
          'Follow a newsletter\'s picks.',
          'That outsources the speculation, not the analysis.',
        ),
        _O(
          'A defensive mix of high-grade bonds and a broad spread of sound shares, rebalanced.',
          'Yes. The defensive investor wants safety and freedom from effort; a simple, balanced mix gives both.',
          right: true,
        ),
        _O(
          'Stay in cash until you have time.',
          'Inflation erodes cash. A defensive portfolio exists exactly for busy people.',
        ),
      ]),
      _Q(
        'Prices are rising fast and your savings sit entirely in bonds. Graham\'s view?',
        [
          _O(
            'Bonds are safe, so stay put.',
            'Fixed payments lose buying power when prices rise. All bonds carries a quiet risk.',
          ),
          _O(
            'Hold a mix of bonds and stocks, without overpaying for shares.',
            'Yes. Stocks are a partial hedge, so he wants balance and attention to price.',
            right: true,
          ),
          _O(
            'Sell all bonds and buy stocks at any price.',
            'Fear of inflation can push you into an expensive market, trading one risk for another.',
          ),
        ],
      ),
      _Q(
        'Two companies: one exciting with a high price to earnings, one dull, steady and cheap. Graham\'s lens?',
        [
          _O(
            'Buy the exciting one: growth justifies any price.',
            'No growth justifies any price. Paying too much is the commonest way to lose.',
          ),
          _O(
            'Prefer the steady one with a record of earnings and dividends at a sensible price.',
            'Yes. He looked for size, a long record, sound finances and a moderate price.',
            right: true,
          ),
          _O(
            'Buy both to be safe.',
            'Owning both doesn\'t answer whether either is worth its price.',
          ),
        ],
      ),
      _Q(
        'You want to pick shares actively. What does Graham ask of you first?',
        [
          _O(
            'A hot sector to focus on.',
            'He warned against chasing popular sectors.',
          ),
          _O(
            'Real time and skill, and a method like buying well below value.',
            'Yes. The enterprising investor earns more only with work most people underestimate.',
            right: true,
          ),
          _O(
            'Willingness to trade often.',
            'Frequent trading adds costs and mistakes, not skill.',
          ),
        ],
      ),
      _Q(
        'A company you own keeps hoarding cash with no clear plan for it. What would Graham have you do?',
        [
          _O(
            'Nothing; managers know best.',
            'He thought shareholders were too passive. Owners have the right to ask.',
          ),
          _O(
            'Ask management to justify the retained cash or pay it out, and vote on that basis.',
            'Yes. Act like a careful owner: retained profits must earn their keep.',
            right: true,
          ),
          _O(
            'Sell at once without looking further.',
            'That skips the owner\'s job of judging the managers by their results.',
          ),
        ],
      ),
      _Q(
        'You think a share is worth 100. At what price does Graham\'s margin of safety say buy?',
        [
          _O(
            'At 100: fair value.',
            'At fair value any error in your estimate costs you.',
          ),
          _O(
            'Well below 100, so that being wrong still leaves you safe.',
            'Yes. The margin of safety absorbs mistakes and bad luck.',
            right: true,
          ),
          _O(
            'Above 100 if it\'s rising.',
            'Paying more because a price is rising is speculation by Graham\'s test.',
          ),
        ],
      ),
    ],
    exercise: BookExercise('Meet Mr Market', [
      'Pick one company you know as a customer.',
      'Write what you think the business is worth to you and why, before looking at its share price.',
      'Then look at the price and note whether Mr Market is offering you a margin of safety.',
    ]),
    reviews: [
      _Q('Three days on: what is Mr Market?', [
        _O(
          'A moody partner whose prices you may ignore or use.',
          'Yes: his offers serve you, never guide you.',
          right: true,
        ),
        _O(
          'The best estimate of a company\'s worth.',
          'Graham\'s point is that it often isn\'t.',
        ),
        _O(
          'A regulator of share prices.',
          'He is an allegory for the market\'s moods.',
        ),
      ]),
      _Q('Two weeks on: why buy with a margin of safety?', [
        _O(
          'To guarantee a profit.',
          'Nothing guarantees one; it limits the damage of being wrong.',
        ),
        _O(
          'So errors and bad luck don\'t ruin you.',
          'Yes: the gap between price and value is your cushion.',
          right: true,
        ),
        _O(
          'Because cheap shares always rise.',
          'Some cheap shares deserve to be cheap.',
        ),
      ]),
    ],
    takeaways: [
      'The price is an offer, not a verdict.',
      'I buy with a margin of safety.',
      'I know whether I am investing or speculating.',
    ],
  ),

  // Daniel Kahneman, Thinking, Fast and Slow (2011). Eight parts.
  BookSharpen(
    book: 'thinking-fast-and-slow',
    checks: [
      _Q(
        'You need to sign a contract in a hurry and it "feels fine". What does this chapter suggest?',
        [
          _O(
            'Trust the feeling: intuition is usually right.',
            'Fast thinking is good with familiar patterns, not with fine print.',
          ),
          _O(
            'Slow down for the parts that matter and read them deliberately.',
            'Yes. Deliberate thinking is lazy; it has to be called in on purpose when stakes are high.',
            right: true,
          ),
          _O(
            'Ask someone else to feel it out.',
            'Their fast thinking has the same limits as yours.',
          ),
        ],
      ),
      _Q(
        'A headline says a city\'s rates of a rare disease are highest in small towns. Your first move?',
        [
          _O(
            'Look for what\'s wrong with small towns.',
            'The mind builds a story from too little data.',
          ),
          _O(
            'Check sample size: small places swing to extremes by chance.',
            'Yes. The lowest rates are in small towns too; that\'s the law of small numbers.',
            right: true,
          ),
          _O(
            'Avoid small towns.',
            'That acts on a story the data doesn\'t support.',
          ),
        ],
      ),
      _Q(
        'A seller opens a negotiation with a very high price. How do you use the chapter on anchors?',
        [
          _O('Meet them halfway.', 'Halfway from an anchor is still anchored.'),
          _O(
            'Set your own number from your research before you hear theirs.',
            'Yes. Anchors pull every estimate; your own prepared number resists the pull.',
            right: true,
          ),
          _O(
            'Ignore it: you are not influenced.',
            'Experiments show anchors move even experts who think they are immune.',
          ),
        ],
      ),
      _Q(
        'Your team had a terrible month, you criticised them, and next month was better. What explains it?',
        [
          _O(
            'The criticism worked.',
            'Maybe, but extreme results tend to be followed by more ordinary ones anyway.',
          ),
          _O(
            'Probably regression to the mean.',
            'Yes. Unusual months are followed by ordinary ones whatever you say, so praise looks useless and blame looks effective.',
            right: true,
          ),
          _O(
            'The team got lucky.',
            'Luck played a part in the bad month too; that is the point of regression.',
          ),
        ],
      ),
      _Q(
        'An expert is very confident about next year\'s market. How much weight do you give it?',
        [
          _O(
            'A lot: confidence reflects skill.',
            'Confidence reflects how coherent the story feels, not whether it is true.',
          ),
          _O(
            'Little, unless the field gives quick, clear feedback.',
            'Yes. Kahneman trusts intuition only where the environment is regular and feedback is fast.',
            right: true,
          ),
          _O(
            'None: experts are always wrong.',
            'Some intuitions, like a nurse\'s or a firefighter\'s, are reliable. It depends on the field.',
          ),
        ],
      ),
      _Q(
        'Your team says the new app will take three months. How do you use the outside view?',
        [
          _O(
            'Trust the team; they know the details best.',
            'Detailed inside views are exactly where the planning fallacy lives.',
          ),
          _O(
            'Check how long similar projects took, start from that, then adjust.',
            'Yes. Start from the base rate of comparable cases, then adjust for real differences.',
            right: true,
          ),
          _O(
            'Add a week to be safe.',
            'A small pad still starts from the hopeful plan, not from what usually happens.',
          ),
        ],
      ),
      _Q(
        'You feel you can\'t sell a falling investment because that would make the loss real. What is at work?',
        [
          _O(
            'Prudence.',
            'Holding to avoid admitting a loss isn\'t prudence; it\'s loss aversion.',
          ),
          _O(
            'Loss aversion: ask if you would buy it today at this price.',
            'Yes. Losses hurt about twice as much as gains please; judging it fresh breaks the spell.',
            right: true,
          ),
          _O(
            'Patience.',
            'Patience is a choice made on the merits, not to avoid a painful feeling.',
          ),
        ],
      ),
      _Q('Planning a holiday, which self should you consult?', [
        _O(
          'Only the experiencing self: the moments matter.',
          'Both matter, but the remembering self is the one that chooses.',
        ),
        _O(
          'Know that memory keeps the peak and the end, and plan those well.',
          'Yes. The remembering self judges by peaks and endings, so a good last day counts more than its length.',
          right: true,
        ),
        _O(
          'Make it as long as possible.',
          'Duration barely affects how it is remembered.',
        ),
      ]),
    ],
    exercise: BookExercise('Catch one fast decision', [
      'Choose one decision this week that costs more than a day\'s pay.',
      'Before deciding, write your first instinct and one number you are anchored on.',
      'Then ask what an outsider, looking at similar cases, would expect, and compare.',
    ]),
    reviews: [
      _Q('Three days on: when is a gut feeling worth trusting?', [
        _O(
          'When it feels strong.',
          'Strength of feeling measures coherence, not accuracy.',
        ),
        _O(
          'When the field is regular and gives quick feedback.',
          'Yes: that is how real skill is learned.',
          right: true,
        ),
        _O(
          'Never.',
          'Skilled intuition exists; it needs the right conditions.',
        ),
      ]),
      _Q(
        'Two weeks on: someone names a big number before you estimate. What do you do?',
        [
          _O(
            'Adjust from it carefully.',
            'Adjustment from an anchor is almost always too small.',
          ),
          _O(
            'Set it aside and build your estimate from your own facts.',
            'Yes: start from your own facts and base rates.',
            right: true,
          ),
          _O(
            'Average it with your guess.',
            'That keeps the anchor in your answer.',
          ),
        ],
      ),
    ],
    takeaways: [
      'When it matters, I slow down on purpose.',
      'I set my number before I hear theirs.',
      'A confident story is not evidence.',
    ],
  ),

  // Robert T. Kiyosaki, Rich Dad Poor Dad (1997). Eight parts.
  BookSharpen(
    book: 'rich-dad-poor-dad',
    checks: [
      _Q(
        'You catch yourself saying "I can\'t afford it". How would the rich dad change the sentence?',
        [
          _O(
            '"I shouldn\'t want it."',
            'That closes the question just the same.',
          ),
          _O(
            '"How could I afford it?"',
            'Yes. The question puts your mind to work on income and options instead of shutting the subject.',
            right: true,
          ),
          _O(
            '"I\'ll buy it on credit."',
            'That answers by adding a liability, the opposite of the lesson.',
          ),
        ],
      ),
      _Q(
        'Your pay rises 10%. Which move breaks the "rat race" the chapter describes?',
        [
          _O(
            'Move to a nicer flat to match the new pay.',
            'Spending rising with pay is the treadmill itself.',
          ),
          _O(
            'Keep spending flat and put the raise toward something that pays you.',
            'Yes. The raise only frees you if it buys assets rather than a bigger lifestyle.',
            right: true,
          ),
          _O(
            'Work more hours for the next raise.',
            'More work for more pay keeps you on the same loop.',
          ),
        ],
      ),
      _Q('You are thinking of buying a car on finance. Apply the asset test.', [
        _O(
          'It is an asset: it has resale value.',
          'Value isn\'t the test. Which way does money flow each month?',
        ),
        _O(
          'It is a liability: payments, insurance and fuel take money out monthly.',
          'Yes. Unless it earns you money, it takes it. That may be fine, but call it what it is.',
          right: true,
        ),
        _O(
          'It is neither.',
          'By Kiyosaki\'s definition everything moves money one way or the other.',
        ),
      ]),
      _Q(
        'A friend on a high salary is always broke. What does this chapter point to?',
        [
          _O(
            'They need a higher salary.',
            'Income rising with spending leaves the same gap, larger.',
          ),
          _O(
            'They need to read their own numbers: income, expenses, assets, liabilities.',
            'Yes. Financial literacy, not income, is the missing piece.',
            right: true,
          ),
          _O(
            'They are unlucky.',
            'Luck isn\'t the pattern the chapter describes.',
          ),
        ],
      ),
      _Q(
        'Your side project pays you 200 a month. What does "mind your own business" suggest you do with it?',
        [
          _O(
            'Spend it on treats: you earned it.',
            'Spending the asset\'s income first keeps the column small.',
          ),
          _O(
            'Reinvest it to grow the asset column, and let later income pay for luxuries.',
            'Yes. Build the asset first; let it, not your savings, buy the luxuries.',
            right: true,
          ),
          _O(
            'Quit your job to focus on it.',
            'Kiyosaki says keep the job while the asset column grows.',
          ),
        ],
      ),
      _Q('You read the tax chapter. What is the sound way to use it today?', [
        _O(
          'Copy his structures exactly.',
          'His specifics are 1990s American law and some are contested.',
        ),
        _O(
          'Learn your own country\'s rules on pensions and allowances, with a qualified adviser.',
          'Yes. The lasting lesson is that knowing the rules is part of financial literacy.',
          right: true,
        ),
        _O(
          'Ignore taxes: they are fixed.',
          'Rules vary and knowing them legally changes what you keep.',
        ),
      ]),
      _Q(
        'Two job offers: one pays 5% more, the other teaches you to sell and manage. The chapter\'s lens?',
        [
          _O(
            'Take the higher pay: money is the point.',
            'Pay matters, but the chapter asks what each job teaches.',
          ),
          _O(
            'Weigh the skills too: selling and managing compound over a career.',
            'Yes. Work to learn: broad skills make you harder to replace.',
            right: true,
          ),
          _O(
            'Take whichever has the better title.',
            'Titles are neither pay nor skill.',
          ),
        ],
      ),
      _Q('Payday arrives. What does "pay yourself first" look like?', [
        _O(
          'Pay bills, then save what\'s left.',
          'What\'s left is usually nothing.',
        ),
        _O(
          'Move a fixed amount to savings and investing that same day.',
          'Yes. Saving first makes it a habit instead of a hope.',
          right: true,
        ),
        _O(
          'Borrow to invest more.',
          'He warns against debt to pay yourself first.',
        ),
      ]),
    ],
    exercise: BookExercise('Draw your two columns', [
      'List everything you own that puts money in your pocket, and everything that takes money out each month.',
      'Pick one liability to shrink this week.',
      'Set up an automatic transfer on payday into something that will pay you back.',
    ]),
    reviews: [
      _Q('Three days on: by Kiyosaki\'s definition, what is an asset?', [
        _O(
          'Anything with resale value.',
          'That\'s the accountant\'s view, not his.',
        ),
        _O(
          'Something that puts money in your pocket.',
          'Yes: the cash-flow test, money in or money out.',
          right: true,
        ),
        _O(
          'Anything you own outright.',
          'Owning it outright can still cost money every month.',
        ),
      ]),
      _Q('Two weeks on: what is the "rat race"?', [
        _O(
          'Fear sends you to work, desire spends the pay, and the loop repeats.',
          'Yes: and raises rarely end it.',
          right: true,
        ),
        _O(
          'Competing for promotions.',
          'It\'s about the money loop, not the office.',
        ),
        _O(
          'Investing in fast-moving markets.',
          'Not his meaning: it is the loop of fear and spending.',
        ),
      ]),
    ],
    takeaways: [
      'An asset puts money in my pocket.',
      'I ask "how could I afford it?"',
      'I pay myself first.',
    ],
  ),

  // John C. Bogle, The Little Book of Common Sense Investing (2007). Eight
  // parts.
  BookSharpen(
    book: 'the-little-book-of-common-sense-investing',
    checks: [
      _Q(
        'An adviser offers to manage your savings to "beat the market" for a fee. What does the parable suggest asking?',
        [
          _O(
            'How much they beat it last year.',
            'One year\'s result says little; the fee is certain every year.',
          ),
          _O(
            'What all the fees add up to, every year.',
            'Yes. Like the cousins\' helpers, every fee comes out of what the businesses earn for you.',
            right: true,
          ),
          _O(
            'Which shares they like.',
            'Their picks matter less than what their help costs.',
          ),
        ],
      ),
      _Q(
        'A fund advertises "above average returns". What does Bogle\'s arithmetic tell you?',
        [
          _O(
            'Most funds can be above average with skill.',
            'Before costs, the average investor earns the market. Most can\'t beat it.',
          ),
          _O(
            'After costs, most active funds must trail the market.',
            'Yes. Investors together are the market; costs pull the group below it.',
            right: true,
          ),
          _O(
            'Advertised returns are always false.',
            'Not false, just selected. The arithmetic is about the group.',
          ),
        ],
      ),
      _Q(
        'Two similar index funds: one costs 0.05% a year, the other 0.8%. Which one, and why?',
        [
          _O(
            'The pricier one: you get what you pay for.',
            'Not in funds. Cost is the one thing reliably linked to worse results.',
          ),
          _O(
            'The cheaper one: costs are certain and they compound.',
            'Yes. Bogle\'s rule: between similar options, pick the cheapest.',
            right: true,
          ),
          _O(
            'Whichever did better last year.',
            'Last year\'s difference is mostly noise.',
          ),
        ],
      ),
      _Q(
        'Prices have risen far faster than company earnings for years. How do you read it?',
        [
          _O(
            'A new era: earnings no longer matter.',
            'Bogle saw that claim in the late 1990s, and its paper gains vanished.',
          ),
          _O(
            'The speculative part is high and may shrink; keep your plan and expectations modest.',
            'Yes. Investment return comes from dividends and earnings; mood can lend and take back.',
            right: true,
          ),
          _O(
            'Sell everything now.',
            'Nobody times the turn reliably. Owning businesses and holding is the plan.',
          ),
        ],
      ),
      _Q(
        'A fund topped the rankings for three years. What should you expect?',
        [
          _O(
            'More of the same.',
            'Top funds tend to drift back toward the average.',
          ),
          _O(
            'Reversion to the mean: past winners often become ordinary.',
            'Yes. Luck, size and style fade, and late money earns less than the fund.',
            right: true,
          ),
          _O(
            'A guaranteed crash.',
            'Not a crash, just a drift back to ordinary.',
          ),
        ],
      ),
      _Q(
        'A new fund promises index safety plus a clever formula to beat the index. Bogle\'s view?',
        [
          _O(
            'Best of both worlds.',
            'It adds costs and a new bet while borrowing the word "index".',
          ),
          _O(
            'Be wary: buy the plain, broad haystack instead.',
            'Yes. The broadest, cheapest index gives a fair share of what all businesses earn.',
            right: true,
          ),
          _O(
            'Trade it actively to capture the edge.',
            'Trading invites exactly the behaviour that hurts returns.',
          ),
        ],
      ),
      _Q(
        'You are 35 with no pension, and markets frighten you. Using the chapter, how do you choose a mix?',
        [
          _O(
            'All in shares: they return most.',
            'Only if you can hold through a crash. Most people can\'t.',
          ),
          _O(
            'Start near your age in bonds, about 35%, and adjust to what you can hold calmly.',
            'Yes. The rough rule is a start; the best mix is the one you won\'t sell in a panic.',
            right: true,
          ),
          _O(
            'All in bonds until markets calm down.',
            'Markets never announce calm. Too little in shares gives up long-term growth.',
          ),
        ],
      ),
      _Q('Markets fall 25% and the news is grim. What does Bogle ask of you?', [
        _O(
          'Switch to cash until it passes.',
          'Timing the market is the habit he warns against most.',
        ),
        _O(
          'Stay the course: keep investing steadily and rebalance.',
          'Yes. Simple isn\'t easy; holding still is the hard part, and it pays.',
          right: true,
        ),
        _O(
          'Buy the funds that fell least.',
          'That chases recent performance, which tends to revert.',
        ),
      ]),
    ],
    exercise: BookExercise('Find your real costs', [
      'Look up the yearly cost (expense ratio) of every fund or pension you hold.',
      'Add any adviser or platform fees, and work out what they come to in money each year.',
      'Note one cheaper broad index option you could switch to.',
    ]),
    reviews: [
      _Q('Three days on: what do investors as a group earn after costs?', [
        _O('The market\'s return.', 'Before costs, yes. After costs, less.'),
        _O(
          'The market\'s return minus what they pay.',
          'Yes: the relentless arithmetic of costs.',
          right: true,
        ),
        _O(
          'More than the market.',
          'Impossible for the group as a whole, once costs are paid.',
        ),
      ]),
      _Q(
        'Two weeks on: what is the most reliable predictor of a fund\'s relative results?',
        [
          _O('Last year\'s performance.', 'It tends to revert to the mean.'),
          _O(
            'Its costs.',
            'Yes: costs are known in advance, and they compound.',
            right: true,
          ),
          _O(
            'The manager\'s reputation.',
            'Reputation follows past results, which fade.',
          ),
        ],
      ),
    ],
    takeaways: [
      'I buy the haystack, not the needle.',
      'Costs are certain; returns are not.',
      'I stay the course.',
    ],
  ),
];
