DROP TABLE IF EXISTS Nashville_Housing_Data;

CREATE TABLE Nashville_Housing_Data(
	UniqueID BIGINT,
	ParcelID VARCHAR(50),
	LandUse VARCHAR(255),
	PropertyAddress VARCHAR(50),
	SaleDate DATE,
	SalePrice BIGINT,
	LegalReference	VARCHAR(255),
	SoldAsVacant VARCHAR(255),
	OwnerName VARCHAR(255),
	OwnerAddress VARCHAR(255),
	Acreage	NUMERIC,
	TaxDistrict	VARCHAR(255),
	LandValue BIGINT,
	BuildingValue BIGINT,
	TotalValue	BIGINT,
	YearBuilt INT,
	Bedrooms INT,
	FullBath INT,	
	HalfBat INT
);

-- Importing the dataset and displaying the first 10 observations.
SELECT *
FROM nashville_housing_data
LIMIT 10;





--Populate propertyaddress column.

SELECT *
FROM nashville_housing_data
--WHERE propertyaddress IS NULL;
ORDER BY parcelid;

SELECT nash1.parcelid, nash1.propertyaddress, nash2.parcelid, nash2.propertyaddress, COALESCE(nash1.propertyaddress, nash2.propertyaddress)
FROM nashville_housing_data nash1
JOIN nashville_housing_data nash2
	ON nash1.parcelid = nash2.parcelid
	AND nash1.uniqueid <> nash2.uniqueid --<> is not equal.
WHERE nash1.propertyaddress IS NULL;

UPDATE nashville_housing_data
SET propertyaddress =  nash2.propertyaddress
FROM nashville_housing_data nash2
WHERE nashville_housing_data.parcelid = nash2.parcelid --Link the main table (unaliased) to the joined table (nash2)
AND nashville_housing_data.uniqueid <> nash2.uniqueid -- Ensure they are different records
AND nashville_housing_data.propertyaddress IS NULL -- Only update the rows where the address is currently NULL
AND nash2.propertyaddress IS NOT NULL; -- Only join to rows that actually have an address to copy





--Breaking out Address into Individual columns (Address, City State)
SELECT propertyaddress
FROM nashville_housing_data;

SELECT
SUBSTRING(propertyaddress, 1, POSITION(','IN propertyaddress)-1) AS Address --The minus one(-1) removes the comma from the address.
,SUBSTRING(propertyaddress, POSITION(','IN propertyaddress)+1 , LENGTH(propertyaddress)) AS City
FROM nashville_housing_data;


ALTER TABLE nashville_housing_data
ADD propertysplitaddress VARCHAR(255)

UPDATE nashville_housing_data
SET propertysplitaddress = SUBSTRING(propertyaddress, 1, POSITION(','IN propertyaddress)-1) 

ALTER TABLE nashville_housing_data
ADD propertysplitcity VARCHAR(255)

UPDATE nashville_housing_data
SET propertysplitcity = SUBSTRING(propertyaddress, POSITION(','IN propertyaddress)+1 , LENGTH(propertyaddress))

SELECT *
FROM nashville_housing_data
LIMIT 10;


SELECT owneraddress
FROM nashville_housing_data;



SELECT
SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',1 )--Owner ADDRESS
,SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',2) -- Owner City
,SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',3) -- Owner STATE
FROM nashville_housing_data;


ALTER TABLE nashville_housing_data
ADD ownersplitaddress VARCHAR(255)

UPDATE nashville_housing_data
SET ownersplitaddress = SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',1)

ALTER TABLE nashville_housing_data
ADD ownersplitcity VARCHAR(255)

UPDATE nashville_housing_data
SET ownersplitcity = SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',2)

ALTER TABLE nashville_housing_data
ADD ownersplitstate VARCHAR(255)

UPDATE nashville_housing_data
SET ownersplitstate = SPLIT_PART(REPLACE(owneraddress, ',','.'),'.',3)

SELECT *
FROM nashville_housing_data;





--Changing the 'Y' and 'N' in "Sold as Vacant" to Yes and No.
SELECT DISTINCT soldasvacant, COUNT(soldasvacant)
FROM nashville_housing_data
GROUP BY soldasvacant
ORDER BY 2;

SELECT
CASE WHEN soldasvacant = 'NO' THEN 'No'
	  WHEN soldasvacant = 'YES' THEN 'Yes'
	  ELSE soldasvacant
	  END
FROM nashville_housing_data

UPDATE nashville_housing_data
SET soldasvacant = CASE WHEN soldasvacant = 'NO' THEN 'No'
	  WHEN soldasvacant = 'YES' THEN 'Yes'
	  ELSE soldasvacant
	  END





--Remove duplicates.
WITH RowNumCTE AS (
SELECT *,
	ROW_NUMBER() OVER(
		PARTITION BY parcelid, propertyaddress,saleprice,saledate,legalreference
		ORDER BY uniqueid
	) row_num
FROM nashville_housing_data
)
DELETE
FROM nashville_housing_data
WHERE uniqueid IN(
	SELECT uniqueid
	FROM RowNumCTE
	WHERE row_num>1
	ORDER BY propertyaddress
);





--Deleting unused columns.
SELECT *
FROM nashville_housing_data;

 ALTER TABLE nashville_housing_data
 DROP COLUMN owneraddress, 
 DROP COLUMN taxdistrict,
 DROP COLUMN propertyaddress;