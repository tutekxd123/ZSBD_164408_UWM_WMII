--1. Dodającą wiersz do tabeli Jobs – z dwoma parametrami wejściowymi określającymi Job_id, Job_title, przetestuj działanie wrzuć wyjątki – co najmniej when others 

CREATE PROCEDURE task1(Job_id_entry IN varchar2,Job_title_entry IN VARCHAR2) IS 
    BEGIN
        INSERT INTO "JOBS" (JOB_ID, JOB_Title) VALUES(Job_id_entry, Job_title_entry);
        EXCEPTION
            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE('Error: Task 1 FAIL');
    END;
EXEC task1('test_dev','testowa')
-- 2. Modyfikującą title w  tabeli Jobs – z dwoma parametrami id dla którego ma być modyfikacja oraz nową wartość dla Job_title – przetestować działanie, dodać swój wyjątek dla no Jobs updated – najpierw sprawdzić numer błędu 
CREATE PROCEDURE task2(Job_id_entry IN varchar2, Job_title_entry IN VARCHAR2) IS 
        updated_rows NUMBER;
        zero_updated EXCEPTION;
    BEGIN
        UPDATE "JOBS" SET JOB_TITLE = Job_title_entry where JOB_ID=Job_id_entry;
        updated_rows := SQL%ROWCOUNT;
        if updated_rows=0 then
            RAISE zero_updated;
        END IF;
        commit;
        exception
            WHEN zero_updated then
                DBMS_OUTPUT.PUT_LINE('Error: Task 2 UPDATED 0 Rows');
            WHEN others then
                DBMS_OUTPUT.PUT_LINE('Error: Task 2 FAIL UNKNOWN');
    END;
EXEC task2('AD_PRES','test')
--3. Usuwającą wiersz z tabeli Jobs  o podanym Job_id– przetestować działanie, dodaj wyjątek dla no Jobs deleted 
CREATE PROCEDURE task3(Job_Id_Val VARCHAR2) IS
    countDelSql NUMBER;
    zero_deleted EXCEPTION;
BEGIN
    DELETE from JOBS where JOBS.JOB_ID=Job_Id_Val;
    countDelSql := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Deleted rows: ' || countDelSql);
    if countDelSql=0 then
        raise zero_deleted;
    end if;
    commit;
    exception
        when zero_deleted then
            rollback;
            DBMS_OUTPUT.PUT_LINE('ZERO DELETED!?');
        when others then
            rollback;
            DBMS_OUTPUT.PUT_LINE('Task3: Error');
        
END;
EXEC task3('AD_PRES');

--4. Wyciągającą zarobki i nazwisko (parametry zwracane przez procedurę) z tabeli employees dla pracownika o przekazanym jako parametr id 

CREATE PROCEDURE TASK4(id_employ NUMBER) IS
    employ employees%ROWTYPE;
    BEGIN
        select * into employ from employees where employees.Employee_id = id_employ FETCH first 1 ROWS ONLY;
        DBMS_OUTPUT.PUT_LINE('Info Pracownik Salary: ' || employ.salary || ' Nazwisko: ' || employ.last_name);
    END;
EXEC task4(100);

-- 5.Dodającą do tabeli employees wiersz – większość parametrów ustawić na domyślne (id poprzez sekwencję), stworzyć wyjątek jeśli wynagrodzenie dodawanego pracownika jest wyższe niż 20000 
CREATE SEQUENCE employee_seq
START WITH 1
INCREMENT BY 1;

create procedure TASK5(first_name_val varchar2, last_name_val varchar2,phone_number_val varchar2 ,email_val varchar2,id_employ_val NUMBER := employee_seq.NEXTVAL , hire_dateNew_val DATE := CURRENT_DATE ,salary_val NUMBER:= 0 ) IS
too_High_Salary EXCEPTION;
BEGIN
    if salary_val>20000 then
        raise too_High_Salary;
    end if;
    INSERT INTO EMPLOYEES(FIRST_NAME,LAST_NAME,PHONE_NUMBER,EMAIL,EMPLOYEE_ID,HIRE_DATE,SALARY) VALUES(first_name_val,last_name_val,phone_number_val, email_val, id_employ_val, hire_dateNew_val, salary_val);
    COMMIT;
    EXCEPTION
        when too_High_Salary then
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('ERROR: TOO HIGH Salary');

END;

-- 6. Przyjmującą jako parametr wejściowy id managera, a parametrem wyjściowym zwraca średnią zarobków osób podległych pod tego managera 
CREATE PROCEDURE task6(id_manager IN NUMBER, avg_result OUT NUMBER) IS
BEGIN
    select AVG(salary) into avg_result from employees where employees.MANAGER_ID=id_manager;
END;

DECLARE
    result NUMBER;
BEGIN
    task6(100, result);

    DBMS_OUTPUT.PUT_LINE('Average salary: ' || result);
END;

-- 7. Aktualizującą wynagrodzenia w departamencie, przyjmującą department_id i procent podwyżki. Zwiększ wynagrodzenia wszystkich pracowników w danym departamencie o podany procent. Sprawdź czy nowe wynagrodzenie mieści się w przedziale min/max_salary z tabeli jobs dla aktualnego stanowiska pracownika. Dodaj wyjątek dla nieistniejącego department_id (sprawdź błąd ORA-02291). 
CREATE PROCEDURE task7(department_id_val IN NUMBER, percentageUpDown IN FLOAT := 1.00) IS
countInvalidSalaryNext NUMBER :=0;
countDepId NUMBER :=0;
InvalidSalary EXCEPTION;
InvalidDepId EXCEPTION;
BEGIN
        --Check Department_ID
        SELECT COUNT(*) INTO countDepId from departments where departments.DEPARTMENT_ID=department_id_val;
        if countDepId =0 then
            raise InvalidDepId;
        end if;
        --Select Invalid Salary
        select COUNT(*) INTO countInvalidSalaryNext from employees
        inner join jobs on jobs.JOB_ID = employees.JOB_ID
        where employees.DEPARTMENT_ID=department_id_val and (employees.salary*percentageUpDown) NOT BETWEEN JOBS.MIN_SALARY AND JOBS.MAX_SALARY;
        if countInvalidSalaryNext>0 then
            raise InvalidSalary;
        end if;
        -- OK mozemy teraz update
        
        update employees set SALARY=SALARY*percentageUpDown where employees.DEPARTMENT_id = department_id_val;
        if SQL%ROWCOUNT =0 then
            DBMS_OUTPUT.PUT_LINE('Warning: No Changed Salary');
        end if;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE("UPDATED SALARY for " || SQL%ROWCOUNT);
        EXCEPTION
            when InvalidDepId THEN
                DBMS_OUTPUT.PUT_LINE('Error Invalid Dep ID');
            when InvalidSalary THEN
                DBMS_OUTPUT.PUT_LINE('Invalid Salary Error');
            when others THEN
                DBMS_OUTPUT.PUT_LINE('Other ERROR task7 Invalid!?');
    
        
END;
EXEC task7(10099,'1.01')

--8. Przenosząca pracownika między departamentami z parametrami employee_id i new_department_id. Sprawdź czy nowy departament istnieje. Dodaj własny wyjątek gdy pracownik nie istnieje. 
CREATE PROCEDURE  task8(employee_id_val IN NUMBER, new_department_id IN NUMBER) IS
manager_ID_Dep NUMBER;
department_not_found exception;
employee_not_found exception;

BEGIN
    --Sprawdzmy czy jest taki department
    SELECT MANAGER_ID into manager_ID_Dep from DEPARTMENTS where DEPARTMENTS.DEPARTMENT_ID=new_department_id;
    -- Mamy manager ID i pewnosc ze department jest
    UPDATE EMPLOYEES set DEPARTMENT_ID=new_department_id, MANAGER_ID= manager_ID_Dep where EMPLOYEE_ID=employee_id_val;
    --Sprawdzmy Ile wynikow update dalo jezeli 0 to na 90% poprostu nie ma takiego employee
    if SQL%ROWCOUNT=0 then
        raise employee_not_found;
    end if;

    COMMIT;
    EXCEPTION
        when NO_DATA_FOUND then
            ROLLBACK;
            DBMS_OUTPUT.put_line('Error: task8 dep not found');
        when employee_not_found then
            ROLLBACK;
            DBMS_OUTPUT.put_line('Error: task8 employee not found');
        when others then
            ROLLBACK;
            DBMS_OUTPUT.put_line('Error: task8 unknown');
    
END;
exec task8(999,90);

--9.Usuwająca departament po department_id tylko jeśli nie ma przypisanych pracowników. Użyj wyjątku WHEN OTHERS i zwróć komunikat o błędzie.
CREATE PROCEDURE task9(department_id_val IN NUMBER) IS
numberCountSql NUMBER;
notFoundDept EXCEPTION;
department_not_empty EXCEPTION;
BEGIN
    --Check Exist Department
    SELECT COUNT(*) into numberCountSql from departments where departments.department_id = department_id_val;
    if numberCountSql=0 then
        raise notFoundDept;
    end if;
    --Now get Count in DEPT Employees
    SELECT COUNT(*) into numberCountSql from employees where employees.department_id=department_id_val;

    if numberCountSql>0 then
        raise department_not_empty;
    end if;

    -- Now Delete Depts if 0
    DELETE FROM DEPARTMENTS where DEPARTMENTS.DEPARTMENT_ID = department_id_val;


    COMMIT;
    EXCEPTION
        when notFoundDept then
            DBMS_OUTPUT.put_line('DEPT: NOT FOUND');
            ROLLBACK;
        WHEN department_not_empty THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('DEPT: HAS EMPLOYEES');
        when OTHERS then
            DBMS_OUTPUT.put_line('TASK 9: Other Error ' || SQLERRM);
            ROLLBACK;
END;

exec task9(260);
