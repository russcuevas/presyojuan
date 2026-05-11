<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="html" indent="yes"/>

  <!-- ═══ Main Template ═══ -->
  <xsl:template match="/">
    <div class="xslt-output">

      <!-- Vendor Cards -->
      <div class="vendor-grid">
        <xsl:for-each select="market/vendors/vendor">
          <div class="vendor-card">
            <div class="vendor-icon">
              <xsl:choose>
                <xsl:when test="@id = 1">&#x1F3EA;</xsl:when>
                <xsl:when test="@id = 2">&#x1F3E0;</xsl:when>
                <xsl:when test="@id = 3">&#x1F3EC;</xsl:when>
                <xsl:when test="@id = 4">&#x1F6D2;</xsl:when>
                <xsl:otherwise>&#x1F3E1;</xsl:otherwise>
              </xsl:choose>
            </div>
            <h3><xsl:value-of select="name"/></h3>
            <div class="vendor-info">
              <span>&#x1F4CD; <xsl:value-of select="location"/></span>
              <span>&#x1F4DE; <xsl:value-of select="contact"/></span>
            </div>
            <div class="rating-stars">
              <xsl:call-template name="render-stars">
                <xsl:with-param name="rating" select="rating"/>
              </xsl:call-template>
              <xsl:text> </xsl:text>
              <xsl:value-of select="rating"/>/5.0
            </div>
          </div>
        </xsl:for-each>
      </div>

      <!-- Price Comparison Tables grouped by category -->
      <xsl:for-each select="market/products/product[not(@category = preceding-sibling::product/@category)]">
        <xsl:variable name="cat" select="@category"/>

        <div class="card" style="margin-top:1.5rem">
          <div class="card-header">
            <h2>
              <xsl:choose>
                <xsl:when test="$cat = 'Rice &amp; Grains'">&#x1F33E;</xsl:when>
                <xsl:when test="$cat = 'Canned Goods'">&#x1F96B;</xsl:when>
                <xsl:when test="$cat = 'Condiments &amp; Spices'">&#x1F9C2;</xsl:when>
                <xsl:when test="$cat = 'Vegetables'">&#x1F966;</xsl:when>
                <xsl:when test="$cat = 'Fruits'">&#x1F34C;</xsl:when>
                <xsl:when test="$cat = 'Meat &amp; Poultry'">&#x1F357;</xsl:when>
                <xsl:when test="$cat = 'Fish &amp; Seafood'">&#x1F41F;</xsl:when>
                <xsl:when test="$cat = 'Dairy &amp; Eggs'">&#x1F95A;</xsl:when>
                <xsl:when test="$cat = 'Beverages'">&#x2615;</xsl:when>
                <xsl:when test="$cat = 'Noodles &amp; Instant'">&#x1F35C;</xsl:when>
                <xsl:otherwise>&#x1F4E6;</xsl:otherwise>
              </xsl:choose>
              <xsl:text> </xsl:text>
              <xsl:value-of select="$cat"/>
            </h2>
            <span class="badge">
              <xsl:value-of select="count(/market/products/product[@category = $cat])"/> items
            </span>
          </div>
          <div class="table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>#</th>
                  <th>Product</th>
                  <th>Unit</th>
                  <th>Palengke Central</th>
                  <th>Aling Nena</th>
                  <th>SM Supermarket</th>
                  <th>Puregold</th>
                  <th>Mang Juan</th>
                </tr>
              </thead>
              <tbody>
                <xsl:for-each select="/market/products/product[@category = $cat]">
                  <xsl:variable name="minPrice">
                    <xsl:for-each select="prices/price">
                      <xsl:sort select="." data-type="number" order="ascending"/>
                      <xsl:if test="position() = 1"><xsl:value-of select="."/></xsl:if>
                    </xsl:for-each>
                  </xsl:variable>
                  <tr>
                    <td><xsl:value-of select="@id"/></td>
                    <td><xsl:value-of select="name"/></td>
                    <td><xsl:value-of select="unit"/></td>
                    <xsl:for-each select="prices/price">
                      <td>
                        <xsl:choose>
                          <xsl:when test=". = $minPrice">
                            <span class="price-cheapest">&#x20B1;<xsl:value-of select="format-number(., '#,##0.00')"/></span>
                          </xsl:when>
                          <xsl:otherwise>
                            &#x20B1;<xsl:value-of select="format-number(., '#,##0.00')"/>
                          </xsl:otherwise>
                        </xsl:choose>
                      </td>
                    </xsl:for-each>
                  </tr>
                </xsl:for-each>
              </tbody>
            </table>
          </div>
        </div>
      </xsl:for-each>

    </div>
  </xsl:template>

  <!-- ═══ Star Rating Helper ═══ -->
  <xsl:template name="render-stars">
    <xsl:param name="rating"/>
    <xsl:param name="current" select="1"/>
    <xsl:if test="$current &lt;= 5">
      <xsl:choose>
        <xsl:when test="$current &lt;= $rating">&#x2B50;</xsl:when>
        <xsl:otherwise>&#x2606;</xsl:otherwise>
      </xsl:choose>
      <xsl:call-template name="render-stars">
        <xsl:with-param name="rating" select="$rating"/>
        <xsl:with-param name="current" select="$current + 1"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

</xsl:stylesheet>
