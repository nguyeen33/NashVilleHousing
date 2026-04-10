/*

Cleaning Data in SQL

*/

Select *
From dbo.NashvilleHousing


--------------------------------------------------------------------

-- Standardize Date format

Select SaleDateConverted, CONVERT(Date, SaleDate)
From dbo.NashvilleHousing

Update NashvilleHousing	
SET SaleDate = CONVERT(Date, SaleDate)

ALTER TABLE NashvilleHousing
Add SaleDateConverted Date;

Update NashvilleHousing	
SET SaleDateConverted = CONVERT(Date, SaleDate)


--------------------------------------------------------------------

-- Populate Property address data

Select *
From DA_project.dbo.NashvilleHousing
--Where PropertyAddress IS NULL
Order by ParcelID



Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress) as UpdatedPropertyAddress
From DA_project.dbo.NashvilleHousing a
JOIN DA_project.dbo.NashvilleHousing b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID] <> b.[UniqueID]
Where a.PropertyAddress is null


Update a
SET a.PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
From DA_project.dbo.NashvilleHousing a
JOIN DA_project.dbo.NashvilleHousing b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID] <> b.[UniqueID]
Where a.PropertyAddress is null




---------------------------------------------------------------------
-- Breaking down the address into components (Address, City, State)
	
Select PropertyAddress
From DA_project.dbo.NashvilleHousing


Select 
SubString(PropertyAddress,1, CHARINDEX(',', PropertyAddress) - 1) as Address
, SubString(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress)) as Address
From DA_project.dbo.NashvilleHousing


Alter Table NashvilleHousing
Add PropertySplitAddress Nvarchar(255);

Update NashvilleHousing	
Set PropertySplitAddress = SubString(PropertyAddress,1, CHARINDEX(',', PropertyAddress) - 1)

Alter Table NashvilleHousing		
Add PropertySplitCity Nvarchar(255);

ALTER TABLE NashvilleHousing
ALTER COLUMN PropertySplitCity NVARCHAR(255);

Update NashvilleHousing	
Set PropertySplitCity = SubString(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress))






Select OwnerAddress
From DA_project.dbo.NashvilleHousing


Select
ParseName(Replace(OwnerAddress, ',', '.'), 3) 
, ParseName(Replace(OwnerAddress, ',', '.'), 2) 
, ParseName(Replace(OwnerAddress, ',', '.'), 1) 
From DA_project.dbo.NashvilleHousing


Alter Table NashvilleHousing
Add OwnerSplitAddress Nvarchar(255);

Update NashvilleHousing	
Set OwnerSplitAddress = ParseName(Replace(OwnerAddress, ',', '.'), 3) 

Alter Table NashvilleHousing		
Add OwnerSplitCity Nvarchar(255);


Update NashvilleHousing	
Set OwnerSplitCity = ParseName(Replace(OwnerAddress, ',', '.'), 2) 


Alter Table NashvilleHousing		
Add OwnerSplitState Nvarchar(255);


Update NashvilleHousing	
Set OwnerSplitState = ParseName(Replace(OwnerAddress, ',', '.'), 1) 



-------------------------------------------------------------------------

-- Change 'Y' and 'N' to 'Yes' and 'No' in "Sold as Vacant"

Select Distinct(SoldAsVacant), Count(SoldAsVacant)
From DA_project.dbo.NashvilleHousing
Group by SoldAsVacant
Order by 2


Select SoldAsVacant
, Case When SoldAsVacant = 'Y' Then 'Yes'
	   When SoldAsVacant = 'N' Then 'No'
       Else SoldAsVacant
       End as UpdatedSoldAsVacant

From DA_project.dbo.NashvilleHousing


Update NashvilleHousing
Set SoldAsVacant = CASE When SoldAsVacant = 'Y' Then 'Yes'
	   When SoldAsVacant = 'N' Then 'No'
       Else SoldAsVacant
       End 






-------------------------------------------------------------------

-- Remove Duplicates 


WITH RowNumCTE As (
Select *,
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID,
				PropertyAddress,
				SalePrice,
				SaleDate,
				LegalReference
				ORDER BY UniqueID) row_num

From DA_project.dbo.NashvilleHousing
)

Select *
From RowNumCTE
Where row_num >1
Order by PropertyAddress


----------------------------------------------------
-- Delete Unnecessary Columns

Alter Table DA_project.dbo.NashvilleHousing
Drop Column OwnerAddress, TaxDistrict, PropertyAddress


Alter Table DA_project.dbo.NashvilleHousing
Drop Column SaleDate

Select *
From DA_project.dbo.NashvilleHousing