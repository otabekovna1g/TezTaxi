create database TezTaxi
go
use TezTaxi

CREATE TABLE dbo.Hourly_Demand (
    Soat TIME PRIMARY KEY,
    Buyurtmalar INT,
    Bajarilgan INT,
    Onlayn_Haydovchilar INT
);

CREATE TABLE dbo.Driver_Retention (
    Hafta INT PRIMARY KEY,
    Faol_Qolganlar INT
);

CREATE TABLE dbo.Driver_Cohort (
    Safarlar_Guruhi VARCHAR(30) PRIMARY KEY,
    Haydovchilar_Ulushi DECIMAL(5,2),
    Faol_Qolganlar_12_Haftada DECIMAL(5,2)
);

CREATE TABLE dbo.Economic_Parameters (
    Parametr_ID INT IDENTITY(1,1) PRIMARY KEY,
    Parametr NVARCHAR(150),
    Qiymat DECIMAL(18,2),
    Birlik NVARCHAR(50)
);

INSERT INTO dbo.Hourly_Demand
VALUES
('00:00',420,405,310),
('01:00',260,250,190),
('02:00',150,144,120),
('03:00',110,106,95),
('04:00',180,171,150),
('05:00',640,595,410),
('06:00',1850,1520,760),
('07:00',3600,2520,1010),
('08:00',4200,2950,1180),
('09:00',3100,2480,1150),
('10:00',1900,1805,1290),
('11:00',1620,1555,1360),
('12:00',1780,1700,1420),
('13:00',1500,1455,1480),
('14:00',1350,1320,1520),
('15:00',1480,1435,1490),
('16:00',2100,1995,1380),
('17:00',3900,2730,1170),
('18:00',4400,3080,1220),
('19:00',3500,2660,1130),
('20:00',2300,2140,1020),
('21:00',1600,1520,880),
('22:00',1100,1056,700),
('23:00',700,679,520);


INSERT INTO dbo.Driver_Retention
VALUES
(1,1000),
(2,870),
(3,690),
(4,560),
(6,470),
(8,425),
(12,390),
(24,355);


INSERT INTO dbo.Driver_Cohort
VALUES
('20 tadan kam',38,14),
('20-39 ta',34,31),
('40 ta va undan kop',28,63);


INSERT INTO dbo.Economic_Parameters
(Parametr, Qiymat, Birlik)
VALUES
(N'O''rtacha safar narxi',24000,N'so''m'),
(N'Komissiya (take rate)',18,N'%'),
(N'Hozirgi bonus sharti',100,N'safar/hafta'),
(N'Hozirgi bonus miqdori',400000,N'so''m'),
(N'Bonus byudjet',2400000000,N'so''m/oy'),
(N'Yangi haydovchini jalb qilish xarajati',180000,N'so''m'),
(N'Yangi haydovchilar oqimi',2400,N'haydovchi/oy'),
(N'Yangi haydovchining birinchi haftadagi o''rtacha safarlari',45,N'safar'),
(N'Toshkentdagi ish kunlari',22,N'kun/oy'),
(N'Dam olish kunlaridagi talab',68,N'%');


SELECT * FROM dbo.Hourly_Demand;  --Jadval 1 — Soatlik talab va taklif (o’rtacha ish kuni, Toshkent)

SELECT * FROM dbo.Driver_Retention; --Jadval 2 — Haydovchi kogortasi (1 000 ta yangi haydovchi, ro’yxatdan o’tgandan keyin)

SELECT * FROM dbo.Driver_Cohort; --Jadval 3 — Birinchi ikki haftadagi safarlar soni va 12-haftadagi faollik

SELECT * FROM dbo.Economic_Parameters; --Jadval 4 — Iqtisodiy parametrlar

--TOPSHIRIQ 1

--a) DONE (create table)

--b) SQL so’rovi bilan hisoblang: kunlik jami buyurtmalar, bajarilganlar, bajarilmaganlar va bajarilish
--darajasi.

--Kunlik jami buyurtmalar va bajarilish darajasi
--Bizga quyidagilar kerak:
--- Jami buyurtmalar.
--- Bajarilgan buyurtmalar.
--- Bajarilmagan buyurtmalar.
--- Bajarilish darajasi (Fulfillment Rate).

SELECT
    SUM(Buyurtmalar) AS Total_Orders,
    SUM(Bajarilgan) AS Completed_Orders,
    SUM(Buyurtmalar - Bajarilgan) AS Uncompleted_Orders,
    CAST(
        SUM(Bajarilgan) * 100.0 / SUM(Buyurtmalar)
        AS DECIMAL(5,2)
    ) AS Fulfillment_Rate
FROM Hourly_Demand;

--Peak guruhidagi bajarilmagan buyurtmalar: 6 610
--Avval peak soatlarni aniq belgilab olishimiz kerak.

--Feedbackdagi 6 610 soni quyidagi soatlar asosida chiqadi:
--- Ertalab: 06:00–09:00
--- Kechqurun: 17:00–19:00
--Ya'ni 06, 07, 08, 09, 17, 18, 19-soatlar.

--Bajarilmagan buyurtmalar formulasi:
--\text{Unfulfilled} = {Buyurtmalar} - text{Bajarilgan}

SELECT
    SUM(Buyurtmalar - Bajarilgan) AS Peak_Bajarilmagan_Buyurtmalar
FROM dbo.Hourly_Demand
WHERE
    (Soat >= '06:00' AND Soat < '10:00')
    OR
    (Soat >= '17:00' AND Soat < '20:00');

--c) Har bir soat uchun utilizatsiya (safar / haydovchi) va bajarilish darajasini hisoblang. Natijani
--bitta jadvalda chiqaring.

SELECT
    Soat,
    Buyurtmalar,
    Bajarilgan,
    Onlayn_Haydovchilar,

    CAST(
        Bajarilgan * 1.0 / Onlayn_Haydovchilar
        AS DECIMAL(10,2)
    ) AS Utilization,

    CAST(
        Bajarilgan * 100.0 / Buyurtmalar
        AS DECIMAL(5,2)
    ) AS Fulfillment_Rate

FROM Hourly_Demand
ORDER BY Soat;

--d) Soatlarni ikki guruhga ajrating: bajarilish darajasi 85% dan past bo’lganlar va qolganlar. Har bir
--guruh uchun jami bajarilmagan buyurtmalar sonini chiqaring.

WITH Hourly_Stats AS (
    SELECT
        Soat,
        Buyurtmalar,
        Bajarilgan,

        (Buyurtmalar - Bajarilgan) AS Uncompleted_Orders,

        Bajarilgan * 100.0 / Buyurtmalar AS Fulfillment_Rate

    FROM Hourly_Demand
)

SELECT
    CASE
        WHEN Fulfillment_Rate < 85
            THEN 'Below 85%'
        ELSE '85% and Above'
    END AS Fulfillment_Group,

    SUM(Uncompleted_Orders) AS Total_Uncompleted_Orders

FROM Hourly_Stats

GROUP BY
    CASE
        WHEN Fulfillment_Rate < 85
            THEN 'Below 85%'
        ELSE '85% and Above'
    END;


--	Yo‘qotilgan komissiyaning necha foizi peak soatlarga to‘g‘ri keladi?
--Bu yerda ikkita narsani hisoblaymiz:
--1. Kun davomida jami qancha buyurtma bajarilmagan?
--2. Shuning qanchasi peak soatlarga to‘g‘ri keladi?
--Birinchi qadam: jami bajarilmagan buyurtmalar.

--Barcha 24 soat bo‘yicha: 43740-36271=7469

--Demak, jami 7 469 ta buyurtma bajarilmagan.

--Ikkinchi qadam: yo‘qotilgan komissiya.

--4-jadvaldan:
--- O‘rtacha safar narxi = 24 000 so‘m.
--- Komissiya = 18%.
--Bitta safardan olinadigan komissiya: 24000 * 0.18=4320


--Jami yo‘qotilgan komissiya: 7469 * 4320=32,266,080


--Peak soatlardagi yo‘qotilgan komissiya: 6610 * 4320=28,555,200


--Uchinchi qadam: foizini hisoblaymiz. {28\,555\,200} / {32\,266\,080} * 100 = 88.5\%


--Yo‘qotilgan komissiya tahlili: 88.5%

--Yo‘qotilgan komissiyaning peak soatlarga to‘g‘ri keladigan ulushi
--Peak: 28 555 200 so‘m

--Qolgan: 3 710 880

--Jami yo‘qotilgan komissiya
--32 266 080 so‘m

WITH Demand_Loss AS (
    SELECT
        Soat,
        Buyurtmalar,
        Bajarilgan,
        Buyurtmalar - Bajarilgan AS Bajarilmagan,
        CASE
            WHEN (Soat >= '06:00' AND Soat < '10:00')
              OR (Soat >= '17:00' AND Soat < '20:00')
            THEN 'Peak'
            ELSE 'Off-Peak'
        END AS Vaqt_Guruhi
    FROM dbo.Hourly_Demand
),
Loss_Summary AS (
    SELECT
        SUM(Bajarilmagan) AS Jami_Yoqotilgan,
        SUM(
            CASE
                WHEN Vaqt_Guruhi = 'Peak'
                THEN Bajarilmagan
                ELSE 0
            END
        ) AS Peak_Yoqotilgan
    FROM Demand_Loss
)
SELECT
    Jami_Yoqotilgan,
    Peak_Yoqotilgan,
    Jami_Yoqotilgan - Peak_Yoqotilgan AS Off_Peak_Yoqotilgan,

    Jami_Yoqotilgan * 4320 AS Jami_Yoqotilgan_Komissiya,

    Peak_Yoqotilgan * 4320 AS Peak_Yoqotilgan_Komissiya,

    CAST(
        Peak_Yoqotilgan * 100.0 / Jami_Yoqotilgan
        AS DECIMAL(5,2)
    ) AS Peak_Yoqotish_Foizi

FROM Loss_Summary;

-- TOPSHIRIQ - 2

--Asosiy savolga javob bering: haydovchi kammi yoki ko’pmi?

--a) Peak soatlar (bajarilish darajasi past bo’lgan soatlar) va kunduzgi soatlar (10:00–15:00) uchun
--o’rtacha utilizatsiyani alohida hisoblang.

WITH Hourly_Stats AS (
    SELECT
        Soat,
        Bajarilgan * 100.0 / Buyurtmalar AS Fulfillment_Rate,
        Bajarilgan * 1.0 / Onlayn_Haydovchilar AS Utilization
    FROM Hourly_Demand
)

SELECT
    AVG(CASE
        WHEN Fulfillment_Rate < 85
        THEN Utilization
    END) AS Peak_Avg_Utilization,

    AVG(CASE
        WHEN Soat >= '10:00' AND Soat <= '15:00'
        THEN Utilization
    END) AS Daytime_Avg_Utilization

FROM Hourly_Stats;

--b) Ikkala raqamni solishtiring. Operatsion direktorning savoliga bir paragrafda javob bering — va
--javobingizda "kam" yoki "ko’p" so’zidan foydalanmang.

--Tahlil natijalariga ko'ra, TezTaxi kompaniyasida asosiy muammo haydovchilar umumiy sonidan ko'ra, 
--ularning kun davomida noto'g'ri taqsimlanganidadir. Peak soatlarda o'rtacha utilization 2.34 ni, 
--kunduzgi 10:00–15:00 oralig'ida esa 1.09 ni tashkil qilmoqda. Bu peak davridagi ko'rsatkich kunduzgi davrga nisbatan 2.14 
--baravar yuqori ekanligini anglatadi. Kunduzgi soatlarda mavjud haydovchilar salohiyatidan to'liq foydalanilmayapti, 
--ayni paytda ertalab va kechki talab yuqori bo'lgan davrlarda buyurtmalarning bajarilish darajasi pasaymoqda. 
--Shu sababli yangi haydovchilarni jalb qilishdan oldin mavjud haydovchilarni peak soatlarga yo'naltirish va 
--buning uchun rag'batlantirish tizimini joriy etish maqsadga muvofiq.

--c) Python da soatlik grafik chizing: bitta o’qda buyurtmalar va bajarilganlar, ikkinchisida onlayn
--haydovchilar. Grafikni ko’rgan odam muammoni 5 soniyada tushunishi kerak.

--DONE (Pythonda)

--d) Agar kunduzgi soatlardagi haydovchi-soatlarning 15% i peak soatlarga ko’chsa va ular peak
--utilizatsiyasi darajasida ishlasa — kuniga qo’shimcha nechta safar bajariladi? Oyiga qancha
--qo’shimcha komissiya daromadi?

--💡 Bu vazifaning mohiyat
--Bir xil ma’lumot "resurs yetishmayapti" va "resurs noto’g’ri taqsimlangan" degan ikki xil xulosaga olib kelishi
--mumkin. Bu ikki xulosaning yechimi butunlay boshqacha va narxi ham butunlay boshqacha.
--Birinchisi — ko’proq haydovchi jalb qilish, ya’ni doimiy xarajat. Ikkinchisi — mavjud haydovchilarni boshqa vaqtga
--ko’chirish, ya’ni bir martalik rag’bat.

WITH Hourly_Stats AS (
    SELECT
        Soat,
        Buyurtmalar,
        Bajarilgan,
        Onlayn_Haydovchilar,

        Bajarilgan * 1.0 / Onlayn_Haydovchilar
            AS Utilization,

        Bajarilgan * 100.0 / Buyurtmalar
            AS Fulfillment_Rate

    FROM Hourly_Demand
),

Calculations AS (
    SELECT
        SUM(
            CASE
                WHEN Soat BETWEEN '10:00' AND '15:00'
                THEN Onlayn_Haydovchilar * 0.15
            END
        ) AS Moved_Driver_Hours,

        AVG(
            CASE
                WHEN Fulfillment_Rate < 85
                THEN Utilization
            END
        ) AS Peak_Utilization

    FROM Hourly_Stats
),

Parameters AS (
    SELECT
        MAX(CASE WHEN Parametr = N'O''rtacha safar narxi'
            THEN Qiymat END) AS Average_Fare,

        MAX(CASE WHEN Parametr = N'Komissiya (take rate)'
            THEN Qiymat END) AS Take_Rate,

        MAX(CASE WHEN Parametr = N'Toshkentdagi ish kunlari'
            THEN Qiymat END) AS Working_Days

    FROM Economic_Parameters
)

SELECT
    ROUND(Moved_Driver_Hours, 2)
        AS Moved_Driver_Hours,

    ROUND(Peak_Utilization, 4)
        AS Peak_Utilization,

    ROUND(Moved_Driver_Hours * Peak_Utilization, 2)
        AS Additional_Rides_Per_Day,

    ROUND(
        Moved_Driver_Hours * Peak_Utilization
        * Average_Fare * Take_Rate / 100,
        2
    ) AS Daily_Additional_Commission,

    ROUND(
        Moved_Driver_Hours * Peak_Utilization
        * Average_Fare * Take_Rate / 100
        * Working_Days,
        2
    ) AS Monthly_Additional_Commission

FROM Calculations
CROSS JOIN Parameters;


--SQL so‘rovlarida to‘liq ma'lumotni chiqarish

SELECT
    Soat,
    Buyurtmalar,
    Bajarilgan,
    Onlayn_Haydovchilar,
    Buyurtmalar - Bajarilgan AS Bajarilmagan,
    CAST(
        Bajarilgan * 100.0 / Buyurtmalar
        AS DECIMAL(5,2)
    ) AS Bajarilish_Foizi
FROM dbo.Hourly_Demand
ORDER BY Soat;


--TO CONCLUDE

--### Eng tig‘iz vaqtlardagi tahlil va yo‘qotilgan komissiya

--Tahlil shuni ko‘rsatadiki, eng tig‘iz vaqtlarda (06:00–09:00 va 17:00–19:00 oralig‘ida) 6 610 ta buyurtma bajarilmay qolgan.

--Kun davomida jami 7 469 ta buyurtma bajarilmagan.

--Bir safar uchun o‘rtacha narx 24 000 so‘mni, kompaniyaning komissiya ulushi esa 18 foizni tashkil etadi. Shu sababli, bajarilmay qolgan har bir buyurtma bo‘yicha taxminiy yo‘qotilgan komissiya miqdori 4 320 so‘mga teng.

--- Jami taxminiy yo‘qotilgan komissiya: 32 266 080 so‘m.
--- Eng tig‘iz vaqtlardagi yo‘qotilgan komissiya: 28 555 200 so‘m.
--- Tig‘iz bo‘lmagan vaqtlardagi yo‘qotilgan komissiya: 3 710 880 so‘m.

--Eng tig‘iz vaqtlar **jami taxminiy yo‘qotilgan komissiyaning taxminan 88,5 foizini** tashkil etadi.

--Bu shuni anglatadiki, kompaniya eng tig‘iz vaqtlarda haydovchilar mavjudligini oshirishga ustuvor ahamiyat qaratishi lozim; chunki bajarilmay qolgan talabning eng katta qismi va potentsial komissiya daromadining asosiy ulushi aynan shu vaqtlarga to‘g‘ri keladi.
