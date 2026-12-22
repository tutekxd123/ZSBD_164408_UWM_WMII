
--1. Stworzyć blok anonimowy wypisujący zmienną numer_max równą maksymalnemu numerowi Departamentu i dodaj do tabeli departamenty – departament z numerem o 10 wiekszym, typ pola dla zmiennej z nazwą nowego departamentu (zainicjować na EDUCATION) ustawić taki jak dla pola department_name w tabeli (%TYPE) 

DECLARE 
    numer_max DEPARTMENTS.department_ID%type;
    department_name DEPARTMENTS.department_name%type := 'EDUCATION';
BEGIN
    select d.department_ID,d.DEPARTMENT_NAME into numer_max, department_name from DEPARTMENTS d where d.department_id= (select MAX(departments.department_id) from departments);
    insert into departments VALUES (numer_max+10,department_name,100,1000);
    DBMS_OUTPUT.PUT_LINE(numer_max);
END;



--2. Do poprzedniego skryptu dodaj instrukcje zmieniającą location_id (3000) dla dodanego departamentu   

DECLARE 
    numer_max DEPARTMENTS.department_ID%type;
    department_name DEPARTMENTS.department_name%type := 'EDUCATION';
BEGIN
    select d.department_ID,d.DEPARTMENT_NAME into numer_max, department_name from DEPARTMENTS d where d.department_id= (select MAX(departments.department_id) from departments);
    insert into departments VALUES (numer_max+10,department_name,100,1000);
    update departments set location_id=3000 where DEPARTMENT_ID=(numer_max+10); 
    DBMS_OUTPUT.PUT_LINE(numer_max);
END;

-- 3.Stwórz tabelę nowa z jednym polem typu varchar a następnie wpisz do niej za pomocą pętli liczby od 1 do 10 bez liczb 4 i 6 
DROP TABLE  "Iteracja";
CREATE TABLE "Iteracja"(
            ID VARCHAR2(30) PRIMARY KEY NOT NULL
);
BEGIN
        FOR i in 1..10 LOOP
            IF i=4 OR i=7 then
                NULL;
            ELSE
                insert into "Iteracja" VALUES (i);
            END IF;
        END LOOP;
    COMMIT;
END;

-- 4. Wyciągnąć informacje z tabeli countries do jednej zmiennej (%ROWTYPE) dla kraju o identyfikatorze ‘CA’. Wypisać nazwę i region_id na ekran
declare
    krajCA countries%ROWTYPE;
begin
    SELECT * FROM COUNTRIES INTO krajCA where country_ID='CA';
    DBMS_OUTPUT.PUT_LINE(krajCA.COUNTRY_NAME);
    DBMS_OUTPUT.PUT_LINE(krajCA.REGION_ID);

END;

-- 5.	Stworzyć blok anonimowy, który zwiększy min_salary o 5% dla stanowisk z job_title zawierającego słowo "Manager". Użyj zmiennej typu jobs%ROWTYPE. Wyświetl liczbę zaktualizowanych rekordów. 
DECLARE
    v_updated_count NUMBER; -- lub INTEGER
BEGIN
    UPDATE JOBS
    SET min_salary = min_salary*1.05 
    WHERE JOB_TITLE like '%Manager%';
    v_updated_count := SQL%ROWCOUNT; -- tu możesz uzyskać liczbę, ale w PL/SQL nie można zwrócić tego bezpośrednio
    DBMS_OUTPUT.PUT_LINE('Liczba aktualizowanych wierszy: ' || v_updated_count);
    ROLLBACK;
END;


-- 6.	Zadeklaruj zmienną przechowującą dane z tabeli JOBS. Znajdź i wypisz na ekran informacje o stanowisku o najwyższej maksymalnej pensji (max_salary

DECLARE 
    v_jobs JOBS%ROWTYPE;
    BEGIN
    SELECT * INTO v_jobs  from JOBS where max_salary=(select MAX(max_salary) from jobs) ;
    DBMS_OUTPUT.PUT_LINE('Stanowisko o najwyższej płacy:');
    DBMS_OUTPUT.PUT_LINE('Nazwa stanowiska: ' || v_jobs.job_id); 
    DBMS_OUTPUT.PUT_LINE('Maksymalna pensja:   ' || v_jobs.max_salary);
END;

-- 7.	Zadeklaruj kursor z parametrem dla region_id. Dla regionu Europe (ID=1) wypisz wszystkie kraje i ich liczbę pracowników wykorzystując podzapytanie

DECLARE

    cursor wypisKrajow(id_regionpar number) is select country_NAME,(select COUNT(*) from employees e1
        inner join DEPARTMENTS d on e1.DEPARTMENT_ID=d.DEPARTMENT_ID
        inner join LOCATIONS l on l.location_ID=d.location_ID
        inner join countries c on l.country_id = c.country_id and c.region_id = id_regionpar
        where c.country_id = countries.country_id) as "Liczba pracowników w regionie" from COUNTRIES where region_id=id_regionpar;
    begin
    for kraj in wypisKrajow(1) loop
        DBMS_OUTPUT.PUT_LINE('Kraj: '|| kraj.country_NAME || ' Liczba pracowników: ' || kraj."Liczba pracowników w regionie");
        
    end loop;
END;

-- 8.	Zadeklaruj kursor jako wynagrodzenie, nazwisko dla departamentu o numerze 50. Dla elementów kursora wypisać na ekran, jeśli wynagrodzenie jest wyższe niż 3100: nazwisko osoby i tekst ‘nie dawać podwyżki’ w przeciwnym przypadku: nazwisko + ‘dać podwyżkę’

DECLARE 
    tekstpodwyzka VARCHAR2(50);
    cursor sprawdzWynagrodzenia is SELECT last_name, salary from employees where department_ID=50;
    begin
    for employ in sprawdzWynagrodzenia loop
        if employ.salary>3100 then
            tekstpodwyzka := 'nie dawać podwyżki';
        ELSE
            tekstpodwyzka := 'dać podwyżkę';
        END IF;
        DBMS_OUTPUT.PUT_LINE(employ.last_name || ' '|| tekstpodwyzka);

    end loop;
    END;

--9.	Zadeklarować kursor zwracający zarobki imię i nazwisko pracownika z parametrami, gdzie pierwsze dwa parametry określają widełki zarobków a trzeci część imienia pracownika. 
DECLARE
cursor getPracownicy(minwidelki number, maxwidelki number, searchs VARCHAR2) is select salary, first_name, last_name from employees where salary BETWEEN minwidelki and maxwidelki and employees.first_name LIKE '%'||searchs||'%';
BEGIN
    DBMS_OUTPUT.PUT_LINE('Pracownicy 1000-5000 A*');
    for employ in getPracownicy(1000,5000,'a') loop
        DBMS_OUTPUT.PUT_LINE(' ' || employ.first_name||' '||employ.last_name||' '|| employ.salary);
    end LOOP;
    DBMS_OUTPUT.PUT_LINE('Pracownicy 5000-20000 u*');
    for employ in getPracownicy(5000,20000,'u') loop
        DBMS_OUTPUT.PUT_LINE(' ' || employ.first_name||' '||employ.last_name||' '|| employ.salary);
    end LOOP;
END;

--10.	Stwórz blok anonimowy,  który dla każdego menedżera (manager_id) obliczy:
--a.	liczbę podwładnych
--b.	różnicę między najwyższą i najniższą pensją w zespole
--c.	Wyniki zapisz do nowej tabeli STATYSTYKI_MENEDZEROW
DECLARE
    cursor getallManager is select DISTINCT MANAGER_ID from DEPARTMENTS where MANAGER_ID IS NOT NULL;
    v_count NUMBER;
    v_diff NUMBER;
BEGIN
    BEGIN
        EXECUTE IMMEDIATE 'DROP table "STATYSTYKI_MENEDZEROW"';
    EXCEPTION
        WHEN others then
        null;
    END;
    EXECUTE IMMEDIATE 'CREATE TABLE "STATYSTYKI_MENEDZEROW"(
        MANAGER_ID NUMBER,
        diffMaxAndMin NUMBER,
        countEmployees NUMBER,
        CONSTRAINT fk_statystyki_employees
            FOREIGN KEY (MANAGER_ID) REFERENCES EMPLOYEES(EMPLOYEE_ID)
    )';
   --Ok Tabela jest
   for manager in getallManager loop
    select  COUNT(*) into v_count from employees where manager_id=manager.MANAGER_ID;
    select (MAX(SALARY) - MIN(SALARY)) INTO v_diff from employees where manager_id=manager.MANAGER_ID;
    EXECUTE IMMEDIATE
        'INSERT INTO STATYSTYKI_MENEDZEROW
        VALUES (:1, :2, :3)'
    USING manager.MANAGER_ID, v_diff, v_count;
   end loop;
    COMMIT;
END;
