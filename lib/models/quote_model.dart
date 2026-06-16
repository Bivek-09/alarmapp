class Quote {
  final String text;
  final String? reference;
  const Quote({required this.text, this.reference});

  static const List<Quote> biblicalQuotes = [
    Quote(text: 'I can do all things through Christ who strengthens me.', reference: 'Philippians 4:13'),
    Quote(text: 'The Lord is my shepherd; I shall not want.', reference: 'Psalm 23:1'),
    Quote(text: 'For God so loved the world that He gave His only begotten Son.', reference: 'John 3:16'),
    Quote(text: 'Trust in the Lord with all your heart, and lean not on your own understanding.', reference: 'Proverbs 3:5'),
    Quote(text: 'Be strong and of good courage; do not be afraid, nor be dismayed, for the Lord your God is with you wherever you go.', reference: 'Joshua 1:9'),
    Quote(text: 'The joy of the Lord is your strength.', reference: 'Nehemiah 8:10'),
    Quote(text: 'Commit your works to the Lord, and your thoughts will be established.', reference: 'Proverbs 16:3'),
    Quote(text: 'Do not be anxious about anything, but in everything by prayer and supplication, with thanksgiving, let your requests be made known to God.', reference: 'Philippians 4:6'),
    Quote(text: 'The steadfast love of the Lord never ceases; His mercies never come to an end; they are new every morning.', reference: 'Lamentations 3:22-23'),
    Quote(text: 'But those who wait on the Lord shall renew their strength; they shall mount up with wings like eagles.', reference: 'Isaiah 40:31'),
    Quote(text: 'Your word is a lamp to my feet and a light to my path.', reference: 'Psalm 119:105'),
    Quote(text: 'Fear not, for I am with you; be not dismayed, for I am your God; I will strengthen you, I will help you, I will uphold you with My righteous right hand.', reference: 'Isaiah 41:10'),
    Quote(text: 'God is our refuge and strength, an ever-present help in trouble.', reference: 'Psalm 46:1'),
    Quote(text: 'Therefore do not worry about tomorrow, for tomorrow will worry about itself. Each day has enough trouble of its own.', reference: 'Matthew 6:34'),
    Quote(text: 'The Lord is my light and my salvation; whom shall I fear?', reference: 'Psalm 27:1'),
  ];

  static const List<Quote> biblicalQuotesNe = [
    Quote(text: 'मलाई शक्ति दिनुहुने ख्रीष्टद्वारा म सबै कुरा गर्न सक्छु।', reference: 'फिलिप्पी ४:१३'),
    Quote(text: 'परमप्रभु मेरो गोठालो हुनुहुन्छ; मलाई कुनै कुराको कमी हुनेछैन।', reference: 'भजनसंग्रह २३:१'),
    Quote(text: 'परमेश्वरले संसारलाई यस्तो प्रेम गर्नुभयो कि उहाँले आफ्नो एकमात्र पुत्र दिनुभयो।', reference: 'यूहन्ना ३:१६'),
    Quote(text: 'आफ्नो सारा हृदयले परमप्रभुमा भरोसा राख; आफ्नै समझमा भर नपर।', reference: 'हितोपदेश ३:५'),
    Quote(text: 'बलियो र साहसी होऊ; नडराऊ, किनकि तिमी जहाँ गए पनि परमप्रभु तिमीसँग हुनुहुन्छ।', reference: 'यहोशू १:९'),
    Quote(text: 'परमप्रभुको आनन्द नै तिमीहरूको शक्ति हो।', reference: 'नहेम्याह ८:१०'),
    Quote(text: 'आफ्ना कामहरू परमप्रभुलाई सुम्प, अनि तिम्रा योजनाहरू स्थिर हुनेछन्।', reference: 'हितोपदेश १६:३'),
    Quote(text: 'कुनै कुरामा चिन्ता नगर; धन्यवादसहित प्रार्थनामा आफ्ना बिन्ती परमेश्वरसमक्ष राख।', reference: 'फिलिप्पी ४:६'),
    Quote(text: 'परमप्रभुको अटल प्रेम कहिल्यै समाप्त हुँदैन; उहाँका कृपाहरू हरेक बिहान नयाँ हुन्छन्।', reference: 'विलाप ३:२२-२३'),
    Quote(text: 'परमप्रभुलाई पर्खनेहरूले नयाँ शक्ति पाउनेछन्।', reference: 'यशैया ४०:३१'),
  ];

  static const List<Quote> secularQuotes = [
    Quote(text: 'The only way to do great work is to love what you do.', reference: 'Steve Jobs'),
    Quote(text: 'Success is not final, failure is not fatal: it is the courage to continue that counts.', reference: 'Winston Churchill'),
    Quote(text: 'Believe you can and you\'re halfway there.', reference: 'Theodore Roosevelt'),
    Quote(text: 'Your time is limited, don\'t waste it living someone else\'s life.', reference: 'Steve Jobs'),
    Quote(text: 'The future belongs to those who believe in the beauty of their dreams.', reference: 'Eleanor Roosevelt'),
    Quote(text: 'It does not matter how slowly you go as long as you do not stop.', reference: 'Confucius'),
    Quote(text: 'Everything you\'ve ever wanted is on the other side of fear.', reference: 'George Addair'),
    Quote(text: 'The only person you are destined to become is the person you decide to be.', reference: 'Ralph Waldo Emerson'),
    Quote(text: 'Act as if what you do makes a difference. It does.', reference: 'William James'),
    Quote(text: 'What lies behind us and what lies before us are tiny matters compared to what lies within us.', reference: 'Ralph Waldo Emerson'),
    Quote(text: 'The best time to plant a tree was 20 years ago. The second best time is now.', reference: 'Chinese Proverb'),
    Quote(text: 'You miss 100% of the shots you don\'t take.', reference: 'Wayne Gretzky'),
    Quote(text: 'Don\'t watch the clock; do what it does. Keep going.', reference: 'Sam Levenson'),
    Quote(text: 'Success usually comes to those who are too busy to be looking for it.', reference: 'Henry David Thoreau'),
    Quote(text: 'The mind is everything. What you think you become.', reference: 'Buddha'),
    Quote(text: 'Push yourself, because no one else is going to do it for you.', reference: 'Unknown'),
    Quote(text: 'Great things never come from comfort zones.', reference: 'Unknown'),
    Quote(text: 'Wake up with determination. Go to bed with satisfaction.', reference: 'Unknown'),
  ];

  static const List<Quote> secularQuotesNe = [
    Quote(text: 'महान काम गर्ने एउटै उपाय भनेको आफूले गर्ने कामलाई माया गर्नु हो।', reference: 'स्टीभ जब्स'),
    Quote(text: 'सफलता अन्तिम होइन, असफलता घातक होइन; अघि बढ्ने साहस नै महत्त्वपूर्ण हो।', reference: 'विन्स्टन चर्चिल'),
    Quote(text: 'तिमी सक्छौ भन्ने विश्वास गर, तिमी आधा बाटो पुगिसक्यौ।', reference: 'थियोडोर रुजवेल्ट'),
    Quote(text: 'तिम्रो समय सीमित छ, अरूको जीवन बाँचेर खेर नफाल।', reference: 'स्टीभ जब्स'),
    Quote(text: 'भविष्य तिनैको हो जसले आफ्ना सपनाको सुन्दरतामा विश्वास गर्छन्।', reference: 'एलेनर रुजवेल्ट'),
    Quote(text: 'ढिलो हिँड्नु समस्या होइन, नरोकिनु महत्त्वपूर्ण हो।', reference: 'कन्फ्युसियस'),
    Quote(text: 'तिमीले चाहेका धेरै कुरा डरको अर्को पट्टि छन्।', reference: 'जर्ज अडेयर'),
    Quote(text: 'तिमी बन्ने व्यक्ति तिमीले रोज्ने व्यक्ति हो।', reference: 'राल्फ वाल्डो एमर्सन'),
    Quote(text: 'तिमीले गर्ने कामले फरक पार्छ भन्ने गरी काम गर। यसले साँच्चै फरक पार्छ।', reference: 'विलियम जेम्स'),
    Quote(text: 'घडी नहेर; घडीले जस्तै निरन्तर चलिरह।', reference: 'साम लेभेन्सन'),
  ];
}
