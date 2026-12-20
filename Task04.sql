use EmployeeDB3
create table Department(DepartmentID int primary key ,DepartmentName varchar(30))
insert into Department values
(1,'IT'),
(2,'Comp'),
(3,'Civil'),
(4,'Sales'),
(5,'')
select * from Department
alter table Employees
add DepartmentID int ,
constraint fk_emp_dept foreign key(DepartmentID)
references Department(DepartmentID)
go
select * from Employees

insert into Employees values 
('E07','Mitesh','1973-11-21',12500,'Jaipur',2),
('E08','Rehnuma','1991-08-19',11000,'Delhi',1),
('E09','Saurabh','1991-10-11',32000,'vadodara',1),
('E10','Parin','2000-03-09',38000,'Gandhinagar',4),
('E11','Jyoti','2000-03-09',10000,'Gandhinagar',1),
('E12','Shivali','1984-09-25',19000,'Surat',2)

select * from Employees
--	Display the department name and highest salary for each of the department of the employees.
select  d.DepartmentName,max(e.Salary) as Max_salary
from Employees e
join Department d on e.DepartmentId=d.DepartmentID
group by d.DepartmentName


--	Count the employees with salary average above ‘IT’ department salary average.
select count(*) as Employees
from Employees 
where Salary >(select avg(Salary) from Employees where DepartmentID = 1)
select * from  Employees
--List all employees details whose birth is in the month of 'august'. (like, where dob = 'august')
select * from Employees
where month(Dob)='8'

--	List all employees details with dob in form of ‘Friday,23 June,1995’ for all employees. 
select *,format(Dob,'dddd,dd MMMM,yyyy') as Formatted_date
from Employees

--	List the employees details who are elder to 'Rajshree'.
select * from Employees
where Dob <(select Dob from Employees where Name = 'Rajeshreekumari')
select * from Employees

--	Create temp table #Emp same as employee table and insert record using select query.
SELECT * 
INTO #Emp 
FROM Employees;
select * from #Emp

--Insert this records in employee table:
insert into Employees values
('E13','Vaishali','1985-03-23',25000,'Surat',3),
('E14','Laxmi','1973-02-14',18000,'Anand',3),
('E15','Shivali','1990-09-05',20000,'',5)
select * from Employees
--	Display the duplicate records in employees.
select Name,count(*) as Duplicate_Count
from Employees 
group by Name
having count(*)>1

--	Insert missing record in temp table #Emp using employee table.
insert into #Emp
select *
from Employees
where ID not in (select(id) from #Emp)
select * from #Emp

--	Find the employee details who not belong any department. 
select * from Employees 
where DepartmentID is null

--	Display the name, salary, department name for those employees
select e.Name,e.Salary,d.DepartmentName 
from Employees e
join Department d on d.DEpartmentID=e.DepartmentID
where e.Salary < (select avg(Salary) from Employees 
				where DepartmentID=e.DepartmentID)


--	Write a query that contains loop that display the all alphabets. 
declare @letter char(1) ='A'
while @letter <= 'Z'
begin
print @letter
set @letter=char(ascii(@letter)+1)
end