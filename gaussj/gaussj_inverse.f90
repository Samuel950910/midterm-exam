! 用 Gauss-Jordan 消去法（gaussj，全主元）求 4x4 矩陣的反矩陣，並驗算
!
! 【來源說明】本程式中的 gaussj 副程式由 AI 自行撰寫，並非 Numerical Recipes 官方原始碼。
!   演算法參考：W. H. Press, S. A. Teukolsky, W. T. Vetterling, B. P. Flannery,
!   Numerical Recipes in Fortran 77, 2nd ed., Cambridge University Press, 1992,
!   §2.1 Gauss-Jordan Elimination（全主元法）。
!   與官方 Fortran 77 版的差異：使用雙精度 real(8)；介面為 gaussj(a, n, b, m)
!   （官方為 gaussj(a,n,np,b,m,mp)、單精度 REAL）；另加印出每一步的工作矩陣。
! 編譯：gfortran -Wall -Wextra -o gaussj_inverse gaussj_inverse.f90
! 執行：./gaussj_inverse
program gaussj_inverse
  implicit none
  integer, parameter :: n = 4, m = 1
  real(8) :: a(n,n), ainv(n,n), b(n,m), xtrue(n), prod(n,n), eye(n,n), r(n)
  integer :: i

  ! 題目：自訂的 4x4 矩陣 A
  !   A = |  2   1   8  -5 |
  !       |  3   6  -4   2 |
  !       |  4  -2   1   3 |
  !       |  1  -3   2   7 |
  a = reshape([ 2d0,  3d0,  4d0,  1d0, &     ! 第 1 行（Fortran 以「行」為主存放）
                1d0,  6d0, -2d0, -3d0, &     ! 第 2 行
                8d0, -4d0,  1d0,  2d0, &     ! 第 3 行
               -5d0,  2d0,  3d0,  7d0], [n,n])
  ! 另外解 A x = b：先指定正確答案 x = (1,2,3,4)，再算出 b = A x
  xtrue = [1d0, 2d0, 3d0, 4d0]
  b(:,1) = matmul(a, xtrue)

  call print_matrix('矩陣 A', a)
  write(*,'(A,4F10.4)') '右邊向量 b = A*(1,2,3,4) = ', b(:,1)

  ! gaussj 會把 ainv 改寫成 A 的反矩陣、把 b 改寫成解 x
  ainv = a
  call gaussj(ainv, n, b, m)

  call print_matrix('反矩陣 A^-1（gaussj 結果）', ainv)

  ! ===== 驗算 =====
  eye = 0d0
  do i = 1, n
    eye(i,i) = 1d0
  end do
  write(*,'(/A)') '===== 驗算 ====='
  prod = matmul(a, ainv)
  call print_matrix('A * A^-1（應為單位矩陣 I）', prod)
  write(*,'(A,ES10.2)') '  max |A*A^-1 - I| = ', maxval(abs(prod - eye))
  prod = matmul(ainv, a)
  call print_matrix('A^-1 * A（應為單位矩陣 I）', prod)
  write(*,'(A,ES10.2)') '  max |A^-1*A - I| = ', maxval(abs(prod - eye))

  write(*,'(/A,4F12.8)') 'gaussj 解出的 x   = ', b(:,1)
  write(*,'(A,4F12.8)')  '正確答案 x        = ', xtrue
  write(*,'(A,ES10.2)')  '  max |x - 正確答案| = ', maxval(abs(b(:,1) - xtrue))
  r = matmul(a, b(:,1)) - matmul(a, xtrue)
  write(*,'(A,ES10.2)')  '  max |A*x - b|     = ', maxval(abs(r))

contains

  ! Gauss-Jordan 消去法（全主元）。a(n,n) 被改寫成反矩陣，b(n,m) 被改寫成 A x = b 的解
  subroutine gaussj(a, n, b, m)
    integer, intent(in) :: n, m
    real(8), intent(inout) :: a(n,n), b(n,m)
    integer :: ipiv(n), indxr(n), indxc(n)
    integer :: i, j, k, l, irow, icol
    real(8) :: big, dum, pivinv, rowtmp(n), btmp(m), coltmp(n)

    ipiv = 0                      ! 記錄每一行（column）是否已當過主元
    irow = 0; icol = 0
    write(*,'(/A)') '===== gaussj 消去過程（全主元）====='
    do i = 1, n
      ! 1. 在還沒用過的列與行中，找絕對值最大的元素當主元
      big = 0d0
      do j = 1, n
        if (ipiv(j) /= 1) then
          do k = 1, n
            if (ipiv(k) == 0) then
              if (abs(a(j,k)) >= big) then
                big = abs(a(j,k)); irow = j; icol = k
              end if
            end if
          end do
        end if
      end do
      ipiv(icol) = ipiv(icol) + 1
      ! 2. 把主元換到對角線上：交換第 irow 列與第 icol 列
      if (irow /= icol) then
        rowtmp = a(irow,:); a(irow,:) = a(icol,:); a(icol,:) = rowtmp
        btmp = b(irow,:);   b(irow,:) = b(icol,:); b(icol,:) = btmp
      end if
      indxr(i) = irow; indxc(i) = icol
      if (irow /= icol) then
        write(*,'(/A,I1,A,I1,A,I1,A,F10.5,A,I1,A,I1,A)') '步驟 ', i, '：主元位置 (', irow, ',', icol, &
             ')，值 = ', a(icol,icol), '，交換第 ', irow, ' 列與第 ', icol, ' 列'
      else
        write(*,'(/A,I1,A,I1,A,I1,A,F10.5,A)') '步驟 ', i, '：主元位置 (', irow, ',', icol, &
             ')，值 = ', a(icol,icol), '，已在對角線上，不需交換'
      end if
      if (abs(a(icol,icol)) < 1d-12) stop '矩陣是奇異矩陣（不可逆）'
      ! 3. 主元列除以主元，使主元變成 1
      pivinv = 1d0 / a(icol,icol)
      a(icol,icol) = 1d0
      a(icol,:) = a(icol,:) * pivinv
      b(icol,:) = b(icol,:) * pivinv
      ! 4. 用主元列把其他各列在這一行的數值消成 0
      do l = 1, n
        if (l /= icol) then
          dum = a(l,icol)
          a(l,icol) = 0d0
          a(l,:) = a(l,:) - a(icol,:) * dum
          b(l,:) = b(l,:) - b(icol,:) * dum
        end if
      end do
      call print_matrix('  步驟後的工作矩陣', a)
    end do
    ! 5. 把先前的列交換，以相反順序換回「行」，得到真正的反矩陣
    do l = n, 1, -1
      if (indxr(l) /= indxc(l)) then
        coltmp = a(:,indxr(l)); a(:,indxr(l)) = a(:,indxc(l)); a(:,indxc(l)) = coltmp
      end if
    end do
  end subroutine gaussj

  ! 印出矩陣
  subroutine print_matrix(title, x)
    character(*), intent(in) :: title
    real(8), intent(in) :: x(:,:)
    integer :: i
    write(*,'(/A)') title
    do i = 1, size(x,1)
      write(*,'(4F14.8)') x(i,:)
    end do
  end subroutine print_matrix

end program gaussj_inverse
