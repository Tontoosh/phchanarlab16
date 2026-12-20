# Тасалбарын үнийн тест дизайн

Хүлээгдэх үнийг `TicketPricing` классын Javadoc дахь дүрмээр тооцов. Амралтын өдөр том хүний 10 000 ₮ тасалбар 12 000 ₮ болно. Арван хүний бүлэгт энэ үнээс 15% хасахад нэг тасалбар 10 200 ₮ болно.

## Эквивалент ангиуд (EP)

| ID | Оролтын муж | Нэг тасалбарын үнэ буюу үйлдэл |
|---|---|---|
| E1 | нас < 0 | IllegalArgumentException |
| E2 | 0–5 нас | 0 ₮ |
| E3 | 6–17 нас | 5 000 ₮ |
| E4 | 18–64 нас | 10 000 ₮ |
| E5 | 65–120 нас | 4 000 ₮ |
| E6 | нас > 120 | IllegalArgumentException |
| W0 | weekend = false | Суурь үнэ хэвээр |
| W1 | weekend = true | Суурь үнэ дээр 20% нэмнэ |
| G0 | groupSize < 1 | IllegalArgumentException |
| G1 | groupSize нь 1–9 | Бүлгийн хөнгөлөлтгүй |
| G2 | groupSize ≥ 10 | Тухайн өдрийн үнийн 85%-ийг төлнө |

## Зааг утгууд (BVA)

| Зааг | Турших утгууд | Шалгах шилжилт |
|---|---|---|
| −1 / 0 нас | −1, 0, 1 | Хүчингүй наснаас үнэгүй тасалбарт |
| 5 / 6 нас | 4, 5, 6, 7 | Үнэгүйгээс хүүхдийн үнэд |
| 17 / 18 нас | 16, 17, 18, 19 | Хүүхдээс том хүний үнэд |
| 64 / 65 нас | 63, 64, 65, 66 | Том хүнээс ахмадын үнэд |
| 120 / 121 нас | 119, 120, 121 | Зөвшөөрөгдөх хамгийн өндөр нас |
| 0 / 1 хүн | −1, 0, 1, 2 | Хүчингүй хэмжээнээс ганц тасалбарт |
| 9 / 10 хүн | 8, 9, 10, 11 | Хөнгөлөлт эхлэх хэмжээ |
| Ажлын / амралтын өдөр | false, true | 9 ба 10 хүний аль алинд өдрийн нөлөөг тусгаарлах |

## Тестийн төлөвлөгөө

Мөр бүр JUnit-ийн тусдаа дуудлага. Үнэ төгрөгөөр өгөгдсөн.

| ID | Дуудлага | Хүлээгдэх үр дүн | EP / BVA |
|---|---|---|---|
| T01 | `basePrice(-1)` | IllegalArgumentException | E1 |
| T02 | `basePrice(0)` | 0 | E2 |
| T03 | `basePrice(1)` | 0 | E2 |
| T04 | `basePrice(4)` | 0 | E2 |
| T05 | `basePrice(5)` | 0 | E2 |
| T06 | `basePrice(6)` | 5000 | E3 |
| T07 | `basePrice(7)` | 5000 | E3 |
| T08 | `basePrice(16)` | 5000 | E3 |
| T09 | `basePrice(17)` | 5000 | E3 |
| T10 | `basePrice(18)` | 10000 | E4 |
| T11 | `basePrice(19)` | 10000 | E4 |
| T12 | `basePrice(63)` | 10000 | E4 |
| T13 | `basePrice(64)` | 10000 | E4 |
| T14 | `basePrice(65)` | 4000 | E5 |
| T15 | `basePrice(66)` | 4000 | E5 |
| T16 | `basePrice(119)` | 4000 | E5 |
| T17 | `basePrice(120)` | 4000 | E5 |
| T18 | `basePrice(121)` | IllegalArgumentException | E6 |
| T19 | `finalPrice(30, false, -1)` | IllegalArgumentException | W0, G0 |
| T20 | `finalPrice(30, true, 0)` | IllegalArgumentException | W1, G0 |
| T21 | `finalPrice(30, false, 1)` | 10000 | W0, G1 |
| T22 | `finalPrice(30, false, 2)` | 10000 | W0, G1 |
| T23 | `finalPrice(30, false, 8)` | 10000 | W0, G1 |
| T24 | `finalPrice(30, false, 9)` | 10000 | W0, G1 |
| T25 | `finalPrice(30, false, 10)` | 8500 | W0, G2 |
| T26 | `finalPrice(30, false, 11)` | 8500 | W0, G2 |
| T27 | `finalPrice(30, true, 9)` | 12000 | W1, G1 |
| T28 | `finalPrice(30, true, 10)` | 10200 | W1, G2 |
| T29 | `finalPrice(65, true, 10)` | 4080 | W1, G2 |
| T30 | `finalPrice(5, true, 10)` | 0 | W1, G2 |
